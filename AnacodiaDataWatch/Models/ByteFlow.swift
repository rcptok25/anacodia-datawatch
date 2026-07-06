/// A paired down/up byte count. Used for every "direction aware" metric in
/// the app — live speed, per-interface pools, and periodic totals all share
/// this same shape so the model and the views stay symmetrical.
struct ByteFlow: Equatable {
    var down: UInt64
    var up: UInt64

    static let zero = ByteFlow(down: 0, up: 0)

    static func + (lhs: ByteFlow, rhs: ByteFlow) -> ByteFlow {
        ByteFlow(down: lhs.down + rhs.down, up: lhs.up + rhs.up)
    }
}
