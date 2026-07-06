import Foundation

/// Persists accumulating byte counters across app launches and handles
/// calendar rollover (midnight for "today", first-of-month for
/// "this month"). Backed by `UserDefaults` — a handful of integers and two
/// dates, flushed periodically rather than on every tick to keep idle disk
/// I/O at zero.
final class UsageStatsStore {
    struct Snapshot: Equatable {
        var todayWifiIn: UInt64 = 0
        var todayWifiOut: UInt64 = 0
        var todayEthernetIn: UInt64 = 0
        var todayEthernetOut: UInt64 = 0
        var monthIn: UInt64 = 0
        var monthOut: UInt64 = 0
    }

    private(set) var snapshot = Snapshot()

    private let defaults: UserDefaults
    private var dayAnchor: Date
    private var monthAnchor: Date
    private var ticksSincePersist = 0
    private let persistEveryNTicks = 10

    private enum Key {
        static let todayWifiIn = "stats.todayWifiIn"
        static let todayWifiOut = "stats.todayWifiOut"
        static let todayEthernetIn = "stats.todayEthernetIn"
        static let todayEthernetOut = "stats.todayEthernetOut"
        static let monthIn = "stats.monthIn"
        static let monthOut = "stats.monthOut"
        static let dayAnchor = "stats.dayAnchor"
        static let monthAnchor = "stats.monthAnchor"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let calendar = Calendar.current
        let now = Date()
        let startOfToday = calendar.startOfDay(for: now)
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? startOfToday

        let storedDayAnchor = defaults.object(forKey: Key.dayAnchor) as? Date ?? .distantPast
        let storedMonthAnchor = defaults.object(forKey: Key.monthAnchor) as? Date ?? .distantPast

        var loaded = Snapshot(
            todayWifiIn: UInt64(defaults.integer(forKey: Key.todayWifiIn)),
            todayWifiOut: UInt64(defaults.integer(forKey: Key.todayWifiOut)),
            todayEthernetIn: UInt64(defaults.integer(forKey: Key.todayEthernetIn)),
            todayEthernetOut: UInt64(defaults.integer(forKey: Key.todayEthernetOut)),
            monthIn: UInt64(defaults.integer(forKey: Key.monthIn)),
            monthOut: UInt64(defaults.integer(forKey: Key.monthOut))
        )

        if storedDayAnchor < startOfToday {
            loaded.todayWifiIn = 0
            loaded.todayWifiOut = 0
            loaded.todayEthernetIn = 0
            loaded.todayEthernetOut = 0
        }
        if storedMonthAnchor < startOfMonth {
            loaded.monthIn = 0
            loaded.monthOut = 0
        }

        self.snapshot = loaded
        self.dayAnchor = startOfToday
        self.monthAnchor = startOfMonth

        persist(force: true)
    }

    func recordDelta(kind: InterfaceKind, bytesIn: UInt64, bytesOut: UInt64) {
        guard bytesIn > 0 || bytesOut > 0 else { return }

        rolloverIfNeeded()

        switch kind {
        case .wifi:
            snapshot.todayWifiIn += bytesIn
            snapshot.todayWifiOut += bytesOut
        case .ethernet:
            snapshot.todayEthernetIn += bytesIn
            snapshot.todayEthernetOut += bytesOut
        case .other:
            return
        }

        snapshot.monthIn += bytesIn
        snapshot.monthOut += bytesOut

        ticksSincePersist += 1
        if ticksSincePersist >= persistEveryNTicks {
            persist(force: true)
        }
    }

    func resetAll() {
        snapshot = Snapshot()
        persist(force: true)
    }

    /// Call before the app terminates to make sure the latest counters
    /// (which may not have hit the periodic persistence threshold yet)
    /// are not lost.
    func flush() {
        persist(force: true)
    }

    private func rolloverIfNeeded() {
        let calendar = Calendar.current
        let now = Date()
        let startOfToday = calendar.startOfDay(for: now)
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? startOfToday

        if startOfToday > dayAnchor {
            snapshot.todayWifiIn = 0
            snapshot.todayWifiOut = 0
            snapshot.todayEthernetIn = 0
            snapshot.todayEthernetOut = 0
            dayAnchor = startOfToday
        }

        if startOfMonth > monthAnchor {
            snapshot.monthIn = 0
            snapshot.monthOut = 0
            monthAnchor = startOfMonth
        }
    }

    private func persist(force: Bool) {
        ticksSincePersist = 0
        defaults.set(Int(snapshot.todayWifiIn), forKey: Key.todayWifiIn)
        defaults.set(Int(snapshot.todayWifiOut), forKey: Key.todayWifiOut)
        defaults.set(Int(snapshot.todayEthernetIn), forKey: Key.todayEthernetIn)
        defaults.set(Int(snapshot.todayEthernetOut), forKey: Key.todayEthernetOut)
        defaults.set(Int(snapshot.monthIn), forKey: Key.monthIn)
        defaults.set(Int(snapshot.monthOut), forKey: Key.monthOut)
        defaults.set(dayAnchor, forKey: Key.dayAnchor)
        defaults.set(monthAnchor, forKey: Key.monthAnchor)
    }
}
