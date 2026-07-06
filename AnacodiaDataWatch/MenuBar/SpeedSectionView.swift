import SwiftUI

/// Section 1 — the kinetic, twice-a-second-feeling download/upload
/// readout. Download is tinted emerald to match the menu bar's own
/// "active data flow" language; upload stays neutral silver.
struct SpeedSectionView: View {
    let download: UInt64
    let upload: UInt64

    var body: some View {
        HStack(spacing: 10) {
            speedTile(direction: "↓", label: "DOWNLOAD", value: download, tint: Theme.emerald)
            speedTile(direction: "↑", label: "UPLOAD", value: upload, tint: Theme.textPrimary)
        }
    }

    private func speedTile(direction: String, label: String, value: UInt64, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(Theme.monoFont(9, weight: .semibold))
                .tracking(1.0)
                .foregroundStyle(Theme.textSecondary)

            HStack(spacing: 4) {
                Text(direction)
                    .foregroundStyle(tint)
                Text(ByteFormatter.speedString(fromBytesPerSecond: value))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .font(Theme.monoFont(15, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardBackground))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.cardStroke, lineWidth: 1))
    }
}
