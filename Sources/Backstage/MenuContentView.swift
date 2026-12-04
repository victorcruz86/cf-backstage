import AppKit
import SwiftUI

/// The popover shown from the menu bar icon.
struct MenuContentView: View {
    @Bindable var state: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            Divider()
            controls
            Divider()
            appList
            Divider()
            footer
        }
        .padding(14)
        .frame(width: 320)
        .onAppear { state.reloadCatalog() }
    }

    // MARK: - Sections

    private var header: some View {
        HStack {
            Image(systemName: "theatermasks.fill")
                .font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text("Backstage").font(.headline)
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Open Stage") {
                openWindow(id: StageWindow.id)
                NSApp.activate()
            }
        }
    }

    @ViewBuilder
    private var controls: some View {
        if state.engine.phase == .permissionDenied {
            permissionBanner
        }

        Toggle(isOn: $state.isRevealed) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Reveal selected apps")
                Text(state.isHotKeyAvailable ? "Hotkey: ⌃⌥⌘B" : "Hotkey ⌃⌥⌘B unavailable (used by another app)")
                    .font(.caption)
                    .foregroundStyle(state.isHotKeyAvailable ? Color.secondary : Color.orange)
            }
        }
        .toggleStyle(.switch)

        Picker("Mode", selection: $state.mode) {
            ForEach(FilterMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
        .pickerStyle(.radioGroup)
        .labelsHidden()

        Toggle("Crop out Dock and menu bar", isOn: $state.cropDockAndMenuBar)
        Toggle("Hide notification banners", isOn: $state.hideNotifications)
        Toggle("Show icon in Dock", isOn: $state.showInDock)

        if NSScreen.screens.count > 1 {
            Picker("Display", selection: $state.displayID) {
                Text("Main display").tag(CGDirectDisplayID?.none)
                ForEach(NSScreen.screens, id: \.self) { screen in
                    Text(screen.localizedName).tag(screen.displayID)
                }
            }
        }
    }

    private var permissionBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Screen Recording permission is required.", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            HStack {
                Button("Open Settings") {
                    CGRequestScreenCaptureAccess()
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
                        NSWorkspace.shared.open(url)
                    }
                }
                Button("Relaunch") { relaunch() }
            }
            Text("Grant access to Backstage, then relaunch it.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var appList: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(state.mode == .hideSelected ? "Apps to hide" : "Apps to show")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button {
                    state.addAppFromDisk()
                } label: {
                    Label("Add…", systemImage: "plus")
                }
                .buttonStyle(.borderless)
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(state.catalog) { entry in
                        AppRow(
                            entry: entry,
                            isOn: Binding(
                                get: { state.isSelected(entry.bundleID) },
                                set: { state.setSelected(entry.bundleID, $0) }
                            )
                        )
                    }
                }
            }
            .frame(height: 240)
        }
    }

    private var footer: some View {
        HStack {
            Text("Share the “Backstage Stage” window in your call.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }
        }
    }

    // MARK: - Helpers

    private var statusText: String {
        let engine = state.engine
        switch engine.phase {
        case .idle: return "Stage closed"
        case .starting: return "Starting capture…"
        case .running:
            if state.isRevealed { return "Capturing · selected apps revealed" }
            return engine.isBlackedOut ? "Capturing · applying filter…" : "Capturing · filter active"
        case .permissionDenied: return "Permission needed"
        case .failed(let message): return "Stopped: \(message)"
        }
    }

    private func relaunch() {
        let url = Bundle.main.bundleURL
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, _ in
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
    }
}

private struct AppRow: View {
    let entry: AppEntry
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 8) {
                Image(nsImage: entry.icon)
                    .resizable()
                    .frame(width: 18, height: 18)
                Text(entry.name)
                    .lineLimit(1)
                if !entry.isRunning {
                    Text("not running")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .toggleStyle(.checkbox)
    }
}
