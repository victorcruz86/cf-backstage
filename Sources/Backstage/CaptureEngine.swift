import AppKit
import CoreMedia
@preconcurrency import ScreenCaptureKit

/// Captures one display through ScreenCaptureKit, applies the current `FilterPolicy`
/// and publishes complete frames into `frameLayer`.
///
/// The engine fails closed: whenever it cannot guarantee the filter is applied, it
/// clears the layer instead of showing a possibly unfiltered frame.
@MainActor
@Observable
final class CaptureEngine {
    enum Phase: Equatable {
        case idle
        case starting
        case running
        case permissionDenied
        case failed(String)
    }

    private(set) var phase: Phase = .idle
    /// True while a filter change is pending. Frames are not shown during a blackout.
    private(set) var isBlackedOut = false

    /// Layer that receives the filtered frames. The Stage window hosts it.
    @ObservationIgnored let frameLayer: CALayer = {
        let layer = CALayer()
        layer.contentsGravity = .resizeAspect
        layer.backgroundColor = NSColor.black.cgColor
        return layer
    }()

    @ObservationIgnored private var policy = FilterPolicy()
    @ObservationIgnored private var stream: SCStream?
    @ObservationIgnored private var receiver: FrameReceiver?
    @ObservationIgnored private let sampleQueue = DispatchQueue(label: "dev.cf.backstage.frames", qos: .userInteractive)

    @ObservationIgnored private var refreshInFlight = false
    @ObservationIgnored private var refreshQueued = false
    @ObservationIgnored private var blackoutGeneration = 0
    /// Hidden apps that launched but are not part of the filter yet, with their launch time.
    @ObservationIgnored private var pendingLaunches: [String: Date] = [:]
    /// Frames to drop after a blackout ends, in case older frames are still in flight.
    @ObservationIgnored private var framesToSkip = 0
    @ObservationIgnored private var periodicRefresh: Task<Void, Never>?
    /// Describes the filter and configuration the stream currently uses, to skip no-op updates.
    @ObservationIgnored private var appliedSignature: String?
    /// Keeps App Nap from throttling capture while the Stage window is covered.
    @ObservationIgnored private var captureActivity: NSObjectProtocol?

    /// How long to wait for a freshly launched hidden app to show up in the shareable content.
    private let pendingLaunchTimeout: TimeInterval = 10

    var isCapturing: Bool { stream != nil }

    // MARK: - Public API

    /// Applies a new policy. Any change except revealing blacks out the Stage until
    /// the new filter is active, so a hidden app never flashes on screen.
    func apply(_ newPolicy: FilterPolicy) {
        guard newPolicy != policy else { return }
        let onlyRevealing = newPolicy.isRevealed && !policy.isRevealed
            && { var a = newPolicy; a.isRevealed = false; return a == policy }()
        policy = newPolicy
        refresh(blackoutUntilApplied: !onlyRevealing)
    }

    /// Called when an app on the hidden list is about to launch or just launched while capturing.
    /// Blacks out the Stage until the app is part of an applied filter.
    func hiddenAppIsLaunching(bundleID: String) {
        guard stream != nil else { return }
        pendingLaunches[bundleID] = Date()
        refresh(blackoutUntilApplied: true)
    }

    /// Called when any app launches or quits, so the filter tracks the current app list.
    func runningAppsDidChange() {
        refresh(blackoutUntilApplied: false)
    }

    func start() {
        guard stream == nil, phase != .starting else { return }
        phase = .starting
        beginBlackout()
        Task { await startStream() }
    }

    func stop() {
        periodicRefresh?.cancel()
        periodicRefresh = nil
        appliedSignature = nil
        if let captureActivity {
            ProcessInfo.processInfo.endActivity(captureActivity)
            self.captureActivity = nil
        }
        let stream = self.stream
        self.stream = nil
        self.receiver = nil
        clearFrame()
        if phase == .running || phase == .starting { phase = .idle }
        if let stream {
            Task { try? await stream.stopCapture() }
        }
    }

    // MARK: - Stream lifecycle

    private func startStream() async {
        let generation = blackoutGeneration
        do {
            let (filter, config, _, signature) = try await makeFilterAndConfiguration()
            let receiver = FrameReceiver(
                onFrame: { [weak self] surface in
                    Task { @MainActor in self?.show(surface) }
                },
                onStop: { [weak self] message in
                    Task { @MainActor in self?.fail(message) }
                }
            )
            let stream = SCStream(filter: filter, configuration: config, delegate: receiver)
            try stream.addStreamOutput(receiver, type: .screen, sampleHandlerQueue: sampleQueue)
            try await stream.startCapture()

            // A stop() may have happened while we were starting.
            guard phase == .starting else {
                try? await stream.stopCapture()
                return
            }
            self.stream = stream
            self.receiver = receiver
            appliedSignature = signature
            captureActivity = ProcessInfo.processInfo.beginActivity(
                options: [.userInitiated, .latencyCritical],
                reason: "Capturing the screen for the Stage window"
            )
            phase = .running
            if generation == blackoutGeneration {
                endBlackout()
            } else {
                // The policy changed while starting: apply it before showing anything.
                refresh(blackoutUntilApplied: true)
            }
            startPeriodicRefresh()
        } catch {
            handle(error)
        }
    }

    /// Rebuilds the filter every second as a safety net for changes the
    /// workspace notifications might miss (for example new windows of new apps).
    private func startPeriodicRefresh() {
        periodicRefresh?.cancel()
        periodicRefresh = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self?.refresh(blackoutUntilApplied: false)
            }
        }
    }

    // MARK: - Filter refresh

    private func refresh(blackoutUntilApplied: Bool) {
        if blackoutUntilApplied { beginBlackout() }
        guard stream != nil else { return }
        if refreshInFlight {
            refreshQueued = true
            return
        }
        refreshInFlight = true
        Task { await performRefresh() }
    }

    private func performRefresh() async {
        defer { refreshInFlight = false }
        repeat {
            refreshQueued = false
            let generation = blackoutGeneration
            guard let stream else { return }
            do {
                let (filter, config, presentBundleIDs, signature) = try await makeFilterAndConfiguration()
                if signature != appliedSignature {
                    try await stream.updateContentFilter(filter)
                    try await stream.updateConfiguration(config)
                    appliedSignature = signature
                }

                // Pending launches are resolved once the app is part of an applied filter,
                // or once they time out (an app without windows has nothing to leak).
                let now = Date()
                pendingLaunches = pendingLaunches.filter { id, launchedAt in
                    !presentBundleIDs.contains(id) && now.timeIntervalSince(launchedAt) < pendingLaunchTimeout
                }
                if generation == blackoutGeneration && pendingLaunches.isEmpty {
                    endBlackout()
                } else if !pendingLaunches.isEmpty {
                    try? await Task.sleep(for: .milliseconds(250))
                    refreshQueued = true
                }
            } catch {
                handle(error)
                return
            }
        } while refreshQueued
    }

    /// Builds the content filter and stream configuration for the current policy.
    /// Also returns the bundle IDs of every app present in the shareable content, and a
    /// signature that changes whenever the filter or configuration would change.
    private func makeFilterAndConfiguration() async throws
        -> (SCContentFilter, SCStreamConfiguration, Set<String>, String)
    {
        // Include off-screen windows so minimized apps and apps on other Spaces are
        // already excluded when their windows come back.
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        let targetID = policy.displayID ?? CGMainDisplayID()
        guard let display = content.displays.first(where: { $0.displayID == targetID }) ?? content.displays.first else {
            throw CaptureError.noDisplay
        }

        let ownBundleID = Bundle.main.bundleIdentifier
        let notificationsBundleID = "com.apple.notificationcenterui"
        let apps = content.applications
        let presentBundleIDs = Set(apps.map(\.bundleIdentifier))

        let filter: SCContentFilter
        let filterKind: String
        let filterApps: [SCRunningApplication]
        if policy.isRevealed {
            filterApps = apps.filter { app in
                app.bundleIdentifier == ownBundleID
                    || (policy.hideNotifications && app.bundleIdentifier == notificationsBundleID)
            }
            filterKind = "exclude"
            filter = SCContentFilter(display: display, excludingApplications: filterApps, exceptingWindows: [])
        } else {
            switch policy.mode {
            case .hideSelected:
                filterApps = apps.filter { app in
                    app.bundleIdentifier == ownBundleID
                        || policy.hiddenBundleIDs.contains(app.bundleIdentifier)
                        || (policy.hideNotifications && app.bundleIdentifier == notificationsBundleID)
                }
                filterKind = "exclude"
                filter = SCContentFilter(display: display, excludingApplications: filterApps, exceptingWindows: [])
            case .showOnlySelected:
                filterApps = apps.filter { app in
                    app.bundleIdentifier != ownBundleID && policy.showOnlyBundleIDs.contains(app.bundleIdentifier)
                }
                filterKind = "include"
                filter = SCContentFilter(display: display, including: filterApps, exceptingWindows: [])
            }
        }

        let config = SCStreamConfiguration()
        let screen = NSScreen.screens.first { $0.displayID == display.displayID }
        let scale = screen?.backingScaleFactor ?? 2
        var sourceRect = CGRect(x: 0, y: 0, width: display.width, height: display.height)
        if policy.cropDockAndMenuBar, let screen {
            sourceRect = screen.visibleRectInDisplaySpace
            config.sourceRect = sourceRect
        }
        config.width = Int(sourceRect.width * scale)
        config.height = Int(sourceRect.height * scale)
        config.minimumFrameInterval = CMTime(value: 1, timescale: 30)
        config.pixelFormat = kCVPixelFormatType_32BGRA
        config.queueDepth = 5
        config.showsCursor = true
        config.capturesAudio = false

        let appKeys = filterApps.map { "\($0.bundleIdentifier)#\($0.processID)" }.sorted()
        let signature = [
            filterKind,
            appKeys.joined(separator: ","),
            String(display.displayID),
            NSStringFromRect(sourceRect),
            "\(config.width)x\(config.height)",
        ].joined(separator: "|")

        return (filter, config, presentBundleIDs, signature)
    }

    // MARK: - Frames

    private func show(_ surface: SurfaceBox) {
        guard phase == .running, !isBlackedOut else { return }
        if framesToSkip > 0 {
            framesToSkip -= 1
            return
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        frameLayer.contents = surface.surface
        CATransaction.commit()
    }

    private func beginBlackout() {
        blackoutGeneration += 1
        isBlackedOut = true
        clearFrame()
    }

    private func endBlackout() {
        guard isBlackedOut else { return }
        isBlackedOut = false
        framesToSkip = 2
    }

    private func clearFrame() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        frameLayer.contents = nil
        CATransaction.commit()
    }

    // MARK: - Errors

    private func handle(_ error: Error) {
        if !CGPreflightScreenCaptureAccess() {
            stop()
            phase = .permissionDenied
        } else {
            fail(error.localizedDescription)
        }
    }

    private func fail(_ message: String) {
        stop()
        phase = .failed(message)
    }
}

enum CaptureError: LocalizedError {
    case noDisplay

    var errorDescription: String? {
        switch self {
        case .noDisplay: "No display is available to capture."
        }
    }
}

/// Carries an IOSurface across threads. The surface is only read on the main actor.
struct SurfaceBox: @unchecked Sendable {
    let surface: IOSurfaceRef
}

/// Receives sample buffers on the capture queue and forwards complete frames.
private final class FrameReceiver: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    private let onFrame: @Sendable (SurfaceBox) -> Void
    private let onStop: @Sendable (String) -> Void

    init(onFrame: @escaping @Sendable (SurfaceBox) -> Void, onStop: @escaping @Sendable (String) -> Void) {
        self.onFrame = onFrame
        self.onStop = onStop
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, sampleBuffer.isValid,
              let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false)
                as? [[SCStreamFrameInfo: Any]],
              let rawStatus = attachments.first?[.status] as? Int,
              SCFrameStatus(rawValue: rawStatus) == .complete,
              let pixelBuffer = sampleBuffer.imageBuffer,
              let surface = CVPixelBufferGetIOSurface(pixelBuffer)?.takeUnretainedValue()
        else { return }
        onFrame(SurfaceBox(surface: surface))
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        onStop(error.localizedDescription)
    }
}

extension NSScreen {
    var displayID: CGDirectDisplayID? {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
    }

    /// The visible frame (no Dock, no menu bar) in the display's own coordinate
    /// space: points, origin at the top-left corner, as ScreenCaptureKit expects.
    var visibleRectInDisplaySpace: CGRect {
        CGRect(
            x: visibleFrame.minX - frame.minX,
            y: frame.maxY - visibleFrame.maxY,
            width: visibleFrame.width,
            height: visibleFrame.height
        )
    }
}
