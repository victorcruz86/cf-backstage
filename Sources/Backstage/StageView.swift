import AppKit
import SwiftUI

/// The window you share in the video call. It shows the filtered capture, or a
/// neutral placeholder whenever a filtered frame cannot be guaranteed.
struct StageView: View {
    let state: AppState

    private var engine: CaptureEngine { state.engine }

    var body: some View {
        ZStack {
            Color.black
            FrameLayerView(frameLayer: engine.frameLayer)
            if let message = placeholderMessage {
                Text(message)
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .frame(minWidth: 480, minHeight: 300)
        .onAppear { engine.start() }
        .onDisappear { engine.stop() }
    }

    /// Text shown to call participants when no frame is displayed.
    /// It never mentions which apps are hidden.
    private var placeholderMessage: String? {
        switch engine.phase {
        case .running: nil
        case .idle, .starting: "Starting…"
        case .permissionDenied: "Screen sharing is paused."
        case .failed: "Screen sharing is paused."
        }
    }
}

/// Hosts the engine's `CALayer` so frames are drawn without going through SwiftUI.
private struct FrameLayerView: NSViewRepresentable {
    let frameLayer: CALayer

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let root = CALayer()
        root.backgroundColor = NSColor.black.cgColor
        view.layer = root
        view.wantsLayer = true

        frameLayer.frame = view.bounds
        frameLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        root.addSublayer(frameLayer)
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
