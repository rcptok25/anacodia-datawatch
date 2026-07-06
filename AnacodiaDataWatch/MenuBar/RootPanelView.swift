import SwiftUI

/// The full frosted HUD panel shown when the status item is clicked.
/// Pure composition — every section is its own view, this just lays them
/// out over the `.hudWindow` glass background.
struct RootPanelView: View {
    @ObservedObject var model: NetworkStatsModel
    @ObservedObject var launchAtLogin: LaunchAtLoginManager

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PanelHeaderView(isActive: model.isOnline)

            Rectangle().fill(Theme.divider).frame(height: 1)

            VStack(alignment: .leading, spacing: 18) {
                SpeedSectionView(download: model.downloadSpeed, upload: model.uploadSpeed)
                InterfaceSectionView(wifi: model.wifiToday, ethernet: model.ethernetToday)
                PeriodicUsageSectionView(today: model.todayTotal, month: model.monthTotal)
                TopProcessesSectionView(processes: model.topProcesses)
            }
            .padding(16)

            Rectangle().fill(Theme.divider).frame(height: 1)

            FooterControlsView(launchAtLogin: launchAtLogin, onReset: model.resetStats)
        }
        .frame(width: 300)
        .background(VisualEffectView(material: .hudWindow, blendingMode: .behindWindow))
    }
}
