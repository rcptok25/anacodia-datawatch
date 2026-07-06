import Foundation

/// The single source of truth for every number the UI renders. Owns the
/// two background monitors, republishes their output as `@Published`
/// state on the main actor, and bridges live deltas into the persisted
/// today/month store.
@MainActor
final class NetworkStatsModel: ObservableObject {
    @Published private(set) var downloadSpeed: UInt64 = 0
    @Published private(set) var uploadSpeed: UInt64 = 0
    @Published private(set) var wifiToday: ByteFlow = .zero
    @Published private(set) var ethernetToday: ByteFlow = .zero
    @Published private(set) var todayTotal: ByteFlow = .zero
    @Published private(set) var monthTotal: ByteFlow = .zero
    @Published private(set) var topProcesses: [ProcessUsage] = []
    @Published private(set) var isOnline: Bool = false

    private let interfaceMonitor = NetworkInterfaceMonitor()
    private let processMonitor = ProcessUsageMonitor()
    private let store: UsageStatsStore

    init(store: UsageStatsStore = UsageStatsStore()) {
        self.store = store
        refreshPeriodicTotals()
    }

    func start() {
        interfaceMonitor.onSample = { [weak self] sample in
            DispatchQueue.main.async { self?.handle(sample: sample) }
        }
        interfaceMonitor.onConnectivityChange = { [weak self] isSatisfied in
            DispatchQueue.main.async { self?.isOnline = isSatisfied }
        }
        interfaceMonitor.start()

        processMonitor.onUpdate = { [weak self] processes in
            DispatchQueue.main.async { self?.topProcesses = processes }
        }
        processMonitor.start()
    }

    func stop() {
        interfaceMonitor.stop()
        processMonitor.stop()
        store.flush()
    }

    func resetStats() {
        store.resetAll()
        refreshPeriodicTotals()
    }

    private func handle(sample: InterfaceSample) {
        downloadSpeed = UInt64(Double(sample.wifiDeltaIn + sample.ethernetDeltaIn) / sample.elapsed)
        uploadSpeed = UInt64(Double(sample.wifiDeltaOut + sample.ethernetDeltaOut) / sample.elapsed)

        store.recordDelta(kind: .wifi, bytesIn: sample.wifiDeltaIn, bytesOut: sample.wifiDeltaOut)
        store.recordDelta(kind: .ethernet, bytesIn: sample.ethernetDeltaIn, bytesOut: sample.ethernetDeltaOut)
        refreshPeriodicTotals()
    }

    private func refreshPeriodicTotals() {
        let snapshot = store.snapshot
        wifiToday = ByteFlow(down: snapshot.todayWifiIn, up: snapshot.todayWifiOut)
        ethernetToday = ByteFlow(down: snapshot.todayEthernetIn, up: snapshot.todayEthernetOut)
        todayTotal = wifiToday + ethernetToday
        monthTotal = ByteFlow(down: snapshot.monthIn, up: snapshot.monthOut)
    }
}
