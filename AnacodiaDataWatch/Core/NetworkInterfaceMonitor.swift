import Foundation
import Network

/// A one-second delta sample: how many bytes moved through each interface
/// pool since the previous sample, plus the wall-clock interval that
/// elapsed (nominally 1.0s, but never assumed).
struct InterfaceSample {
    var wifiDeltaIn: UInt64 = 0
    var wifiDeltaOut: UInt64 = 0
    var ethernetDeltaIn: UInt64 = 0
    var ethernetDeltaOut: UInt64 = 0
    let elapsed: TimeInterval
}

/// Classifies live interfaces with `NWPathMonitor`, then samples their
/// cumulative byte counters once a second with a `DispatchSourceTimer` and
/// emits the delta. Both primitives are pure `Network`/`Dispatch` — no
/// polling libraries, no third-party reachability shims.
final class NetworkInterfaceMonitor {
    var onSample: ((InterfaceSample) -> Void)?
    var onConnectivityChange: ((Bool) -> Void)?

    private let pathMonitor = NWPathMonitor()
    private let pathQueue = DispatchQueue(label: "com.anacodia.datawatch.pathmonitor")
    private let sampleQueue = DispatchQueue(label: "com.anacodia.datawatch.sampler")
    private var timer: DispatchSourceTimer?

    private var interfaceKinds: [String: InterfaceKind] = [:]
    private var previousCounters: [String: InterfaceByteCounter.Counters] = [:]
    private var previousSampleDate = Date()

    func start() {
        pathMonitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }

            var kinds: [String: InterfaceKind] = [:]
            for interface in path.availableInterfaces {
                kinds[interface.name] = InterfaceKind(nwType: interface.type)
            }

            self.sampleQueue.async { self.interfaceKinds = kinds }
            self.onConnectivityChange?(path.status == .satisfied)
        }
        pathMonitor.start(queue: pathQueue)

        sampleQueue.async { [weak self] in
            self?.previousCounters = InterfaceByteCounter.readAll()
            self?.previousSampleDate = Date()
        }

        let timer = DispatchSource.makeTimerSource(queue: sampleQueue)
        timer.schedule(deadline: .now() + 1, repeating: 1)
        timer.setEventHandler { [weak self] in self?.sample() }
        timer.resume()
        self.timer = timer
    }

    func stop() {
        timer?.cancel()
        timer = nil
        pathMonitor.cancel()
    }

    /// Must only ever run on `sampleQueue` — it owns `previousCounters`,
    /// `previousSampleDate`, and reads `interfaceKinds` without locking.
    private func sample() {
        let now = Date()
        let elapsed = now.timeIntervalSince(previousSampleDate)
        guard elapsed > 0 else { return }

        let current = InterfaceByteCounter.readAll()
        var result = InterfaceSample(elapsed: elapsed)

        for (name, counters) in current {
            guard let kind = interfaceKinds[name], kind != .other else { continue }

            let previous = previousCounters[name]
            let deltaIn = delta(current: counters.bytesIn, previous: previous?.bytesIn)
            let deltaOut = delta(current: counters.bytesOut, previous: previous?.bytesOut)

            switch kind {
            case .wifi:
                result.wifiDeltaIn += deltaIn
                result.wifiDeltaOut += deltaOut
            case .ethernet:
                result.ethernetDeltaIn += deltaIn
                result.ethernetDeltaOut += deltaOut
            case .other:
                break
            }
        }

        previousCounters = current
        previousSampleDate = now

        onSample?(result)
    }

    /// Clamps to zero instead of going negative so an interface reset or a
    /// wrapped 32-bit kernel counter never renders as a nonsensical spike.
    private func delta(current: UInt64, previous: UInt64?) -> UInt64 {
        guard let previous, current >= previous else { return 0 }
        return current - previous
    }
}
