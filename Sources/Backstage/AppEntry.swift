import AppKit

/// An app that can be selected in the menu.
struct AppEntry: Identifiable, Hashable {
    let bundleID: String
    let name: String
    let icon: NSImage
    let isRunning: Bool

    var id: String { bundleID }

    /// Running regular apps (minus Backstage) plus the given saved bundle IDs, sorted by name.
    @MainActor
    static func catalog(including savedBundleIDs: Set<String>) -> [AppEntry] {
        let ownBundleID = Bundle.main.bundleIdentifier
        var entries: [String: AppEntry] = [:]

        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            guard let bundleID = app.bundleIdentifier, bundleID != ownBundleID else { continue }
            entries[bundleID] = AppEntry(
                bundleID: bundleID,
                name: app.localizedName ?? bundleID,
                icon: app.icon ?? NSWorkspace.shared.icon(for: .applicationBundle),
                isRunning: true
            )
        }

        for bundleID in savedBundleIDs where entries[bundleID] == nil {
            let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
            let name = url.map { FileManager.default.displayName(atPath: $0.path) } ?? bundleID
            entries[bundleID] = AppEntry(
                bundleID: bundleID,
                name: name.replacingOccurrences(of: ".app", with: ""),
                icon: url.map { NSWorkspace.shared.icon(forFile: $0.path) }
                    ?? NSWorkspace.shared.icon(for: .applicationBundle),
                isRunning: false
            )
        }

        return entries.values.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
