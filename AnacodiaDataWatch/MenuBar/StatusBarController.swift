import AppKit
import Combine
import SwiftUI

/// Owns the `NSStatusItem` and the `NSPopover` it opens. Subclasses
/// `NSObject` solely because AppKit's target/action pattern requires an
/// Objective-C-addressable target for the status button's click handler.
@MainActor
final class StatusBarController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private let model: NetworkStatsModel
    private var cancellables: Set<AnyCancellable> = []

    init(model: NetworkStatsModel, launchAtLogin: LaunchAtLoginManager) {
        self.model = model
        super.init()

        configureStatusItem()
        configurePopover(launchAtLogin: launchAtLogin)
        observeModel()
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else { return }
        button.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        button.title = "↓ 0 B/s"
        button.action = #selector(togglePopover)
        button.target = self
    }

    private func configurePopover(launchAtLogin: LaunchAtLoginManager) {
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(
            rootView: RootPanelView(model: model, launchAtLogin: launchAtLogin)
        )
    }

    /// The menu bar itself only ever shows the compact, single-metric
    /// download string called out in the spec — the full ↓/↑ breakdown
    /// lives one click away in the panel, where there's room for it.
    private func observeModel() {
        model.$downloadSpeed
            .receive(on: DispatchQueue.main)
            .sink { [weak self] download in
                self?.statusItem.button?.title = "↓ \(ByteFormatter.speedString(fromBytesPerSecond: download))"
            }
            .store(in: &cancellables)
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
