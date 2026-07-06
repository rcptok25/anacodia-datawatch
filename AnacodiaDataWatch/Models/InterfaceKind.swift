import Network

/// The physical transport a network interface rides on.
///
/// DataWatch only cares about the two pools called out in the UI spec —
/// everything else (loopback, `utun`, `awdl`, etc.) is bucketed into
/// `.other` and excluded from the Wi-Fi / Ethernet breakdown entirely.
enum InterfaceKind: Equatable {
    case wifi
    case ethernet
    case other

    init(nwType: NWInterface.InterfaceType) {
        switch nwType {
        case .wifi:
            self = .wifi
        case .wiredEthernet:
            self = .ethernet
        default:
            self = .other
        }
    }
}
