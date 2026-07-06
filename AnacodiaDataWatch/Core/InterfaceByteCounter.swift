import Darwin

/// Reads cumulative link-layer byte counters straight from the kernel via
/// `getifaddrs`. This is the same BSD interface `ifconfig` and `netstat`
/// use — no private frameworks, no elevated privileges.
enum InterfaceByteCounter {
    struct Counters {
        let bytesIn: UInt64
        let bytesOut: UInt64
    }

    /// Returns cumulative in/out byte counts for every interface currently
    /// known to the kernel, keyed by BSD name (`en0`, `en4`, `lo0`, ...).
    ///
    /// Values are cumulative since the interface last came up, not since
    /// this call — callers are expected to diff successive samples.
    static func readAll() -> [String: Counters] {
        var counters: [String: Counters] = [:]

        var listPointer: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&listPointer) == 0, let firstPointer = listPointer else {
            return counters
        }
        defer { freeifaddrs(firstPointer) }

        var cursor: UnsafeMutablePointer<ifaddrs>? = firstPointer
        while let entry = cursor {
            defer { cursor = entry.pointee.ifa_next }

            guard let addrPointer = entry.pointee.ifa_addr,
                  addrPointer.pointee.sa_family == UInt8(AF_LINK),
                  let dataPointer = entry.pointee.ifa_data else {
                continue
            }

            let name = String(cString: entry.pointee.ifa_name)
            let linkData = dataPointer.assumingMemoryBound(to: if_data.self).pointee
            counters[name] = Counters(
                bytesIn: UInt64(linkData.ifi_ibytes),
                bytesOut: UInt64(linkData.ifi_obytes)
            )
        }

        return counters
    }
}
