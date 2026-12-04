import AppKit
import Carbon.HIToolbox

/// Owns the user's settings, persists them and keeps the capture engine in sync.
@MainActor
@Observable
final class AppState {
    let engine = CaptureEngine()

    var mode: FilterMode {
        didSet { persist(); sync() }
    }
    var hiddenBundleIDs: Set<String> {
        didSet { persist(); sync() }
    }
    var showOnlyBundleIDs: Set<String> {
        didSet { persist(); sync() }
    }
    var cropDockAndMenuBar: Bool {
        didSet { persist(); sync() }
    }
    var hideNotifications: Bool {
        didSet { persist(); sync() }
    }
    var displayID: CGDirectDisplayID? {
        didSet { persist(); sync() }
    }
    /// Shows the app icon in the Dock and the app switcher. Off makes Backstage a
    /// menu bar only app.
    var showInDock: Bool {
        didSet { persist(); applyDockPolicy() }
    }
    /// Never persisted: every launch starts with the selected apps hidden.
    var isRevealed = false {
        didSet { sync() }
    }

    /// Apps listed in the menu: running apps plus saved apps that are not running.
    private(set) var catalog: [AppEntry] = []

    /// False when the global hotkey could not be registered (for example, another app owns it).
    private(set) var isHotKeyAvailable = false

    @ObservationIgnored private var hotKey: HotKey?
    @ObservationIgnored private var workspaceObservers: [NSObjectProtocol] = []
    @ObservationIgnored private let defaults = UserDefaults.standard

    private enum Key {
        static let mode = "mode"
        static let hidden = "hiddenBundleIDs"
        static let showOnly = "showOnlyBundleIDs"
        static let crop = "cropDockAndMenuBar"
        static let notifications = "hideNotifications"
        static let display = "displayID"
        static let dock = "showInDock"
    }

    /// The saved Dock setting, readable before an `AppState` exists.
    static var storedShowInDock: Bool {
        UserDefaults.standard.object(forKey: Key.dock) as? Bool ?? true
    }

    init() {
        mode = FilterMode(rawValue: defaults.string(forKey: Key.mode) ?? "") ?? .hideSelected
        hiddenBundleIDs = Set(defaults.stringArray(forKey: Key.hidden) ?? [])
        showOnlyBundleIDs = Set(defaults.stringArray(forKey: Key.showOnly) ?? [])
        cropDockAndMenuBar = defaults.object(forKey: Key.crop) as? Bool ?? true
        hideNotifications = defaults.object(forKey: Key.notifications) as? Bool ?? true
        let storedDisplay = defaults.integer(forKey: Key.display)
        displayID = storedDisplay == 0 ? nil : CGDirectDisplayID(storedDisplay)
        showInDock = Self.storedShowInDock

        sync()
        reloadCatalog()
        observeWorkspace()

        // Control + Option + Command + B toggles reveal.
        hotKey = HotKey(
            keyCode: UInt32(kVK_ANSI_B),
            modifiers: UInt32(controlKey | optionKey | cmdKey)
        ) { [weak self] in
            self?.isRevealed.toggle()
        }
        isHotKeyAvailable = hotKey != nil
        if hotKey == nil {
            NSLog("Backstage: could not register the ⌃⌥⌘B hotkey")
        }
    }

    // MARK: - Selection

    /// The bundle IDs the current mode works with.
    var selectedBundleIDs: Set<String> {
        mode == .hideSelected ? hiddenBundleIDs : showOnlyBundleIDs
    }

    func isSelected(_ bundleID: String) -> Bool {
        selectedBundleIDs.contains(bundleID)
    }

    func setSelected(_ bundleID: String, _ selected: Bool) {
        switch mode {
        case .hideSelected:
            if selected { hiddenBundleIDs.insert(bundleID) } else { hiddenBundleIDs.remove(bundleID) }
        case .showOnlySelected:
            if selected { showOnlyBundleIDs.insert(bundleID) } else { showOnlyBundleIDs.remove(bundleID) }
        }
        reloadCatalog()
    }

    /// Lets the user pick an app bundle that is not running and selects it.
    func addAppFromDisk() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        NSApp.activate()
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            if let bundleID = Bundle(url: url)?.bundleIdentifier {
                setSelected(bundleID, true)
            }
        }
    }

    /// Switches between a regular app (Dock icon, app switcher) and a menu bar only app.
    func applyDockPolicy() {
        Self.applyDockPolicy(showInDock)
    }

    static func applyDockPolicy(_ showInDock: Bool) {
        NSApp.setActivationPolicy(showInDock ? .regular : .accessory)
        if showInDock { NSApp.activate() }
    }

    func reloadCatalog() {
        catalog = AppEntry.catalog(including: hiddenBundleIDs.union(showOnlyBundleIDs))
    }

    // MARK: - Private

    private var policy: FilterPolicy {
        FilterPolicy(
            mode: mode,
            hiddenBundleIDs: hiddenBundleIDs,
            showOnlyBundleIDs: showOnlyBundleIDs,
            isRevealed: isRevealed,
            cropDockAndMenuBar: cropDockAndMenuBar,
            hideNotifications: hideNotifications,
            displayID: displayID
        )
    }

    private func sync() {
        engine.apply(policy)
    }

    private func persist() {
        defaults.set(mode.rawValue, forKey: Key.mode)
        defaults.set(Array(hiddenBundleIDs), forKey: Key.hidden)
        defaults.set(Array(showOnlyBundleIDs), forKey: Key.showOnly)
        defaults.set(cropDockAndMenuBar, forKey: Key.crop)
        defaults.set(hideNotifications, forKey: Key.notifications)
        defaults.set(Int(displayID ?? 0), forKey: Key.display)
        defaults.set(showInDock, forKey: Key.dock)
    }

    private func observeWorkspace() {
        let center = NSWorkspace.shared.notificationCenter
        // `willLaunch` fires before the app shows any window, so the blackout starts early.
        workspaceObservers.append(center.addObserver(
            forName: NSWorkspace.willLaunchApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let bundleID = Self.bundleID(from: note)
            MainActor.assumeIsolated { self?.appWillLaunch(bundleID) }
        })
        workspaceObservers.append(center.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let bundleID = Self.bundleID(from: note)
            MainActor.assumeIsolated { self?.appDidLaunch(bundleID) }
        })
        workspaceObservers.append(center.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.engine.runningAppsDidChange()
                self?.reloadCatalog()
            }
        })
    }

    private nonisolated static func bundleID(from note: Notification) -> String? {
        if let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
            return app.bundleIdentifier
        }
        return note.userInfo?["NSApplicationBundleIdentifier"] as? String
    }

    private func isHiddenNow(_ bundleID: String?) -> Bool {
        guard let bundleID else { return false }
        return mode == .hideSelected && !isRevealed && hiddenBundleIDs.contains(bundleID)
    }

    private func appWillLaunch(_ bundleID: String?) {
        if let bundleID, isHiddenNow(bundleID) {
            // Fail closed: black out the Stage until the new app is part of the filter.
            engine.hiddenAppIsLaunching(bundleID: bundleID)
        }
    }

    private func appDidLaunch(_ bundleID: String?) {
        if let bundleID, isHiddenNow(bundleID) {
            engine.hiddenAppIsLaunching(bundleID: bundleID)
        } else {
            engine.runningAppsDidChange()
        }
        reloadCatalog()
    }
}
