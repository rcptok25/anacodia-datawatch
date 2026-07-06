import SwiftUI

/// The panel's footer: the Launch at Login toggle plus an explicit,
/// confirmation-gated "Reset Stats" action that purges the persisted
/// today/month counters.
struct FooterControlsView: View {
    @ObservedObject var launchAtLogin: LaunchAtLoginManager
    let onReset: () -> Void

    @State private var isShowingResetConfirmation = false

    var body: some View {
        VStack(spacing: 10) {
            Toggle(isOn: Binding(
                get: { launchAtLogin.isEnabled },
                set: { launchAtLogin.setEnabled($0) }
            )) {
                Text("Launch at Login")
                    .font(Theme.monoFont(11))
                    .foregroundStyle(Theme.textPrimary)
            }
            .toggleStyle(.switch)
            .tint(Theme.emerald)

            Button {
                isShowingResetConfirmation = true
            } label: {
                Text("Reset Stats")
                    .font(Theme.monoFont(11, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Theme.textSecondary)
            .background(RoundedRectangle(cornerRadius: 8).stroke(Theme.cardStroke, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .padding(16)
        .confirmationDialog(
            "Reset all usage statistics?",
            isPresented: $isShowingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset", role: .destructive, action: onReset)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears today's and this month's totals. This cannot be undone.")
        }
    }
}
