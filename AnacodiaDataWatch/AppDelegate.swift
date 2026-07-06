import AppKit

/// Owns the app's actual runtime objects. SwiftUI's `App` protocol needs
/// at least one `Scene`, but everything DataWatch does — the status item,
/// the popover, the monitors — is deliberately built by hand here instead
/// of through a Scene, since none of it corresponds to an ordinary window.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private let model = NetworkStatsModel()
    private let launchAtLoginManager = LaunchAtLoginManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusBarController = StatusBarController(model: model, launchAtLogin: launchAtLoginManager)
        model.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        model.stop()
    }
}
