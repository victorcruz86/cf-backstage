import SwiftUI

enum StageWindow {
    static let id = "stage"
    static let title = "Backstage Stage"
}

@main
struct BackstageApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(state: state)
        } label: {
            MenuBarLabel(isRevealed: state.isRevealed)
        }
        .menuBarExtraStyle(.window)

        Window(StageWindow.title, id: StageWindow.id) {
            StageView(state: state)
        }
        .defaultSize(width: 1280, height: 800)
        .defaultLaunchBehavior(.suppressed)
    }
}

/// The menu bar icon. It is on screen for the whole session, so it also hands the
/// app delegate a way to open the Stage window when the Dock icon is clicked.
private struct MenuBarLabel: View {
    let isRevealed: Bool
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Image(systemName: isRevealed ? "eye.fill" : "theatermasks.fill")
            .onAppear {
                AppDelegate.openStage = { openWindow(id: StageWindow.id) }
            }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    static var openStage: (() -> Void)?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Info.plist starts the app as a menu bar only app (LSUIElement); the Dock
        // icon is turned on here, from the saved setting.
        AppState.applyDockPolicy(AppState.storedShowInDock)
    }

    /// Clicking the Dock icon opens (or brings forward) the Stage window.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        Self.openStage?()
        NSApp.activate()
        return false
    }
}
