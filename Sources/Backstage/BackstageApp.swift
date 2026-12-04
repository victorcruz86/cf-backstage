import SwiftUI

enum StageWindow {
    static let id = "stage"
    static let title = "Backstage Stage"
}

@main
struct BackstageApp: App {
    @State private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(state: state)
        } label: {
            Image(systemName: state.isRevealed ? "eye.fill" : "theatermasks.fill")
        }
        .menuBarExtraStyle(.window)

        Window(StageWindow.title, id: StageWindow.id) {
            StageView(state: state)
        }
        .defaultSize(width: 1280, height: 800)
        .defaultLaunchBehavior(.suppressed)
    }
}
