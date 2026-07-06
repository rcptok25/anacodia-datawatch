import SwiftUI

/// Section 2 — decoupled Wi-Fi vs. wired Ethernet pools, each with its own
/// down/up counter for today. Complements the time-based split in
/// `PeriodicUsageSectionView`: this one slices the same data by
/// interface instead of by period.
struct InterfaceSectionView: View {
    let wifi: ByteFlow
    let ethernet: ByteFlow

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "INTERFACES")
            interfaceRow(icon: "wifi", name: "Wi-Fi", flow: wifi)
            interfaceRow(icon: "cable.connector", name: "Ethernet", flow: ethernet)
        }
    }

    private func interfaceRow(icon: String, name: String, flow: ByteFlow) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 14)

            Text(name)
                .font(Theme.monoFont(12))
                .foregroundStyle(Theme.textPrimary)

            Spacer()

            Text("↓ \(ByteFormatter.string(fromBytes: flow.down))")
                .foregroundStyle(Theme.textSecondary)
            Text("↑ \(ByteFormatter.string(fromBytes: flow.up))")
                .foregroundStyle(Theme.textSecondary)
        }
        .font(Theme.monoFont(11))
    }
}
