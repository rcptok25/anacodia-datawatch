import Foundation

/// Formats raw byte counts the way the rest of the system does — "1.2 MB",
/// "420 KB", "1.4 GB" — with precision that tightens up as numbers grow so
/// the panel's numeric columns never jitter in width.
enum ByteFormatter {
    private static let units = ["B", "KB", "MB", "GB", "TB"]

    static func string(fromBytes bytes: UInt64) -> String {
        var value = Double(bytes)
        var unitIndex = 0
        while value >= 1024, unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }

        let precision: Int
        if unitIndex == 0 {
            precision = 0
        } else if value < 100 {
            precision = 1
        } else {
            precision = 0
        }

        return String(format: "%.\(precision)f %@", value, units[unitIndex])
    }

    static func speedString(fromBytesPerSecond bytesPerSecond: UInt64) -> String {
        "\(string(fromBytes: bytesPerSecond))/s"
    }
}
