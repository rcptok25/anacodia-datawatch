import SwiftUI

/// Section 3 — combined (Wi-Fi + Ethernet) totals sliced by time period:
/// today since midnight, and the current billing-style calendar month.
struct PeriodicUsageSectionView: View {
    let today: ByteFlow
    let month: ByteFlow

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "USAGE")
            periodRow(name: "Today", flow: today)
            periodRow(name: "This Month", flow: month)
        }
    }

    private func periodRow(name: String, flow: ByteFlow) -> some View {
        HStack {
            Text(name)
                .font(Theme.monoFont(12))
                .foregroundStyle(Theme.textPrimary)

            Spacer()

            Text(ByteFormatter.string(fromBytes: flow.down + flow.up))
                .font(Theme.monoFont(12, weight: .semibold))
                .foregroundStyle(Theme.emerald)

            Text("↓\(ByteFormatter.string(fromBytes: flow.down)) ↑\(ByteFormatter.string(fromBytes: flow.up))")
                .font(Theme.monoFont(9))
                .foregroundStyle(Theme.textSecondary)
        }
    }
}
