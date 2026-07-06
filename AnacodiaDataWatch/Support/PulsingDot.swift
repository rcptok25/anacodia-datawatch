import SwiftUI

/// The small "kinetic" emerald status dot in the panel header. Idle when
/// the path monitor reports no satisfied route, softly breathing whenever
/// traffic can flow.
struct PulsingDot: View {
    let isActive: Bool

    @State private var isPulsing = false

    var body: some View {
        Circle()
            .fill(isActive ? Theme.emerald : Theme.textSecondary.opacity(0.35))
            .frame(width: 7, height: 7)
            .shadow(color: isActive ? Theme.emerald.opacity(0.85) : .clear, radius: isPulsing ? 5 : 1)
            .scaleEffect(isPulsing ? 1.15 : 0.9)
            .animation(
                isActive ? .easeInOut(duration: 1.1).repeatForever(autoreverses: true) : .default,
                value: isPulsing
            )
            .onAppear { isPulsing = true }
    }
}
