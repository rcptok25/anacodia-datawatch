/// Aggregated network usage for a single, human-identifiable process.
///
/// Helper processes (`X Helper`, `X Helper (Renderer)`, ...) are folded
/// into their parent app's name before this type is ever constructed — see
/// `ProcessUsageMonitor.normalizedName(forPID:fallback:)`.
struct ProcessUsage: Identifiable, Equatable {
    var id: String { name }

    let name: String
    let bytesIn: UInt64
    let bytesOut: UInt64

    var totalBytes: UInt64 { bytesIn + bytesOut }
}
