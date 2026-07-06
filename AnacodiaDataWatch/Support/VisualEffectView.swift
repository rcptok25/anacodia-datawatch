import AppKit
import SwiftUI

/// SwiftUI has no native materials API on macOS, so the frosted HUD look
/// is a thin `NSViewRepresentable` bridge straight to `NSVisualEffectView`.
/// `.hudWindow` is always dark regardless of system appearance, which is
/// exactly the "deep rich dark panel" the design calls for.
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blendingMode: NSVisualEffectView.BlendingMode = .behindWindow

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        view.wantsLayer = true
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
