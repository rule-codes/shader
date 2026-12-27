#if Cardinal
    public import Shader
    import Synchronization

    #if canImport(Metal)
        public import Metal
    #endif

    extension Shader.Metal {
        public final class Timing: Sendable {
            // SAFETY: recorded from Metal's command buffer completion handler on its own thread; no await inside.
            private let kept = Mutex<[Swift.String: Shader.Metal.Timing.Entry]>([:])

            public init() {}
        }
    }

    extension Shader.Metal.Timing {
        public func record(_ name: Swift.String, seconds: Double) {
            kept.withLock { entries in
                var entry = entries[name] ?? Shader.Metal.Timing.Entry(name: name)
                entry.count += 1
                entry.seconds += seconds
                entries[name] = entry
            }
        }

        public var entries: [Shader.Metal.Timing.Entry] {
            kept.withLock { $0.values.sorted { $0.seconds > $1.seconds } }
        }

        public var report: Swift.String {
            let entries = entries
            let whole = entries.reduce(0) { $0 + $1.seconds }
            var text = "kernel\truns\tseconds\tms a run\tshare\n"
            for entry in entries {
                let each = 1000 * entry.seconds / Double(entry.count)
                let share = whole > 0 ? 100 * entry.seconds / whole : 0
                text += "\(entry.name)\t\(entry.count)\t\(Self.fixed(entry.seconds, 3))\t\(Self.fixed(each, 3))\t\(Self.fixed(share, 1))%\n"
            }
            return text
        }

        static func fixed(_ value: Double, _ places: Int) -> Swift.String {
            var scale = 1.0
            for _ in 0..<places { scale *= 10 }
            guard let whole = Int(exactly: (value * scale).rounded()) else { return "\(value)" }
            let digits = Swift.String(whole.magnitude)
            let padded = Swift.String(repeating: "0", count: Swift.max(places + 1 - digits.utf8.count, 0)) + digits
            return "\(whole < 0 ? "-" : "")\(padded.dropLast(places)).\(padded.suffix(places))"
        }
    }

    #if canImport(Metal)
        extension Shader.Metal.Timing {
            public func record(_ name: Swift.String, of commands: any MTLCommandBuffer) {
                commands.addCompletedHandler { [self] done in
                    guard done.status == .completed else { return }
                    record(name, seconds: done.gpuEndTime - done.gpuStartTime)
                }
            }
        }
    #endif
#endif
