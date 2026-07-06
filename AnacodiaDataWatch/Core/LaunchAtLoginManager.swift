import Foundation
import ServiceManagement

/// Thin, observable wrapper around `SMAppService.mainApp` — the modern,
/// non-deprecated replacement for `SMLoginItemSetEnabled` /
/// `LSSharedFileList` on macOS 13+. No helper login-item target, no extra
/// bundle: registering the main app itself is all that's required.
@MainActor
final class LaunchAtLoginManager: ObservableObject {
    @Published private(set) var isEnabled: Bool

    init() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            // Registration can fail (e.g. user declined in System Settings).
            // Falling through and re-reading `.status` below keeps the
            // toggle truthful to actual system state either way.
        }
        isEnabled = SMAppService.mainApp.status == .enabled
    }
}
