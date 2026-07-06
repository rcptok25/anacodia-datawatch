import SwiftUI

/// The small tracked-out all-caps eyebrow label used above every section
/// in the panel ("INTERFACES", "USAGE", "TOP PROCESSES", ...).
struct SectionLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.monoFont(9, weight: .semibold))
            .tracking(1.2)
            .foregroundStyle(Theme.textSecondary)
    }
}
