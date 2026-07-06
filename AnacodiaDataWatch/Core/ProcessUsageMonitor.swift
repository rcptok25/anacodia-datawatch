import AppKit
import Darwin
import Foundation

/// Surfaces the top network-consuming processes on the system.
///
/// macOS has no public, unprivileged API that hands out per-process byte
/// counters directly. The kernel's own network-statistics socket
/// (`NSTAT`) is what `nettop` and Activity Monitor's Network tab are built
/// on, but its wire format lives in private headers that are not part of
/// the public SDK. Rather than hand-rolling those structs — which would be
/// liable to break silently on any future OS release — DataWatch shells
/// out to `/usr/bin/nettop` itself, a stable, Apple-shipped, unprivileged
/// binary, and parses its logging-mode CSV output. It is still a zero
/// third-party-dependency, pure system-API approach: `Process` and `Pipe`
/// are plain Foundation.
final class ProcessUsageMonitor {
    var onUpdate: (([ProcessUsage]) -> Void)?

    private let queue = DispatchQueue(label: "com.anacodia.datawatch.processmonitor")
    private var timer: DispatchSourceTimer?
    private let sampleInterval: TimeInterval
    private let nettopPath = "/usr/bin/nettop"

    init(sampleInterval: TimeInterval = 3.0) {
        self.sampleInterval = sampleInterval
    }

    func start() {
        guard FileManager.default.isExecutableFile(atPath: nettopPath) else { return }

        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: sampleInterval)
        timer.setEventHandler { [weak self] in self?.sample() }
        timer.resume()
        self.timer = timer
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }

    private func sample() {
        guard let output = runNettop() else { return }
        let usages = Self.parse(output: output)
        onUpdate?(usages)
    }

    private func runNettop() -> String? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: nettopPath)
        // -P: per-process summary. -L 1: one CSV-formatted sample, then exit.
        process.arguments = ["-P", "-L", "1", "-J", "bytes_in,bytes_out"]

        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
        } catch {
            return nil
        }

        let data = outputPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(data: data, encoding: .utf8)
    }

    /// Parses `nettop -L` CSV rows of the form `name.pid,bytesIn,bytesOut,`,
    /// resolves each PID to a friendly display name, folds helper
    /// processes into their parent app, and returns entries sorted by
    /// total traffic, busiest first.
    static func parse(output: String) -> [ProcessUsage] {
        var totals: [String: (bytesIn: UInt64, bytesOut: UInt64)] = [:]

        for line in output.split(separator: "\n") {
            let fields = line.split(separator: ",", omittingEmptySubsequences: false)
            guard fields.count >= 3,
                  let bytesIn = UInt64(fields[1].trimmingCharacters(in: .whitespaces)),
                  let bytesOut = UInt64(fields[2].trimmingCharacters(in: .whitespaces)) else {
                continue // header row and any malformed lines land here
            }

            let identifier = fields[0]
            guard let separatorIndex = identifier.lastIndex(of: "."),
                  let pid = pid_t(identifier[identifier.index(after: separatorIndex)...]) else {
                continue
            }

            let truncatedName = String(identifier[identifier.startIndex..<separatorIndex])
            let displayName = normalizedName(forPID: pid, fallback: truncatedName)

            var entry = totals[displayName] ?? (0, 0)
            entry.bytesIn += bytesIn
            entry.bytesOut += bytesOut
            totals[displayName] = entry
        }

        return totals
            .map { ProcessUsage(name: $0.key, bytesIn: $0.value.bytesIn, bytesOut: $0.value.bytesOut) }
            .filter { $0.totalBytes > 0 }
            .sorted { $0.totalBytes > $1.totalBytes }
    }

    /// Prefers the Launch Services display name (matches Dock / Activity
    /// Monitor, e.g. "Google Chrome"), falls back to the executable's path
    /// component for background daemons, and finally to nettop's own
    /// (possibly truncated) name if the process has already exited.
    /// "AppName Helper (Renderer)"-style children collapse into "AppName".
    private static func normalizedName(forPID pid: pid_t, fallback: String) -> String {
        var resolved = fallback

        if let app = NSRunningApplication(processIdentifier: pid), let name = app.localizedName {
            resolved = name
        } else {
            var buffer = [Int8](repeating: 0, count: 4096)
            if proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 {
                resolved = (String(cString: buffer) as NSString).lastPathComponent
            }
        }

        if let helperRange = resolved.range(of: " Helper") {
            resolved = String(resolved[..<helperRange.lowerBound])
        }

        return resolved
    }
}
