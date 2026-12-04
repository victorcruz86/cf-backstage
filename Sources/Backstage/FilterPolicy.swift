import CoreGraphics

/// How the selected apps are treated in the shared image.
enum FilterMode: String, CaseIterable, Identifiable, Sendable {
    /// Everything is visible except the selected apps.
    case hideSelected
    /// Only the selected apps are visible.
    case showOnlySelected

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hideSelected: "Hide selected apps"
        case .showOnlySelected: "Show only selected apps"
        }
    }
}

/// A snapshot of every setting the capture filter depends on.
struct FilterPolicy: Equatable, Sendable {
    var mode: FilterMode = .hideSelected
    var hiddenBundleIDs: Set<String> = []
    var showOnlyBundleIDs: Set<String> = []
    /// When true, the selected apps are temporarily shown (only Backstage itself stays hidden).
    var isRevealed = false
    /// Crops the capture to the screen's visible frame, which removes the Dock and the menu bar.
    var cropDockAndMenuBar = true
    /// Excludes notification banners.
    var hideNotifications = true
    /// Display to capture. `nil` means the main display.
    var displayID: CGDirectDisplayID?
}
