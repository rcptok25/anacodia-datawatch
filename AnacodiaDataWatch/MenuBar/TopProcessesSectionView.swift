import SwiftUI

/// Section 4 — "the premium feature". The three processes currently
/// responsible for the most combined traffic, ranked and byte-formatted.
struct TopProcessesSectionView: View {
    let processes: [ProcessUsage]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "TOP PROCESSES")

            if processes.isEmpty {
                Text("No active connections yet")
                    .font(Theme.monoFont(11))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(Array(processes.prefix(3).enumerated()), id: \.element.id) { index, process in
                    HStack(spacing: 8) {
                        Text("\(index + 1)")
                            .font(Theme.monoFont(10, weight: .bold))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(width: 12, alignment: .leading)

                        Text(process.name)
                            .font(Theme.monoFont(12))
                            .foregroundStyle(Theme.textPrimary)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        Spacer(minLength: 8)

                        Text(ByteFormatter.string(fromBytes: process.totalBytes))
                            .font(Theme.monoFont(12, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
    }
}
