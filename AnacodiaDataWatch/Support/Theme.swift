import SwiftUI

/// Every color and font in the panel is pulled from here. Deep dark
/// panels, crisp silver text, kinetic emerald for anything "live" — no
/// magic numbers scattered through the view files.
enum Theme {
    static let textPrimary = Color(red: 0.90, green: 0.92, blue: 0.94)
    static let textSecondary = Color(red: 0.58, green: 0.62, blue: 0.66)
    static let emerald = Color(red: 0.20, green: 0.94, blue: 0.60)
    static let divider = Color.white.opacity(0.08)
    static let cardBackground = Color.white.opacity(0.05)
    static let cardStroke = Color.white.opacity(0.07)

    static func monoFont(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
