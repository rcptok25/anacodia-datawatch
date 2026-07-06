import SwiftUI

/// "ANACODIA // DATAWATCH" — the monospace wordmark plus live status dot
/// that anchors the top of the dropdown panel.
struct PanelHeaderView: View {
    let isActive: Bool

    var body: some View {
        HStack(spacing: 8) {
            PulsingDot(isActive: isActive)
            Text("ANACODIA // DATAWATCH")
                .font(Theme.monoFont(11, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(Theme.textPrimary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
