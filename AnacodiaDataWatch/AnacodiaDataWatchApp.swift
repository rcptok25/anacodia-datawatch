import SwiftUI

@main
struct AnacodiaDataWatchApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // No window in this app — the status item and its popover are
        // created imperatively by AppDelegate. `Settings` is the lightest
        // possible Scene that satisfies SwiftUI's App protocol without
        // ever presenting anything of its own.
        Settings {
            EmptyView()
        }
    }
}
