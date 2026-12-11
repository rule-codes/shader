#if WebGPU
    public import Cardinal
    public import Ordinal
    public import Shader

    extension Shader.WebGPU {
        public struct Heap: Sendable {
            public private(set) var capacity: Cardinal
            public private(set) var top: Ordinal = 0

            public init(words capacity: Cardinal) {
                self.capacity = capacity
                #if os(WASI)
                    shaderWebGPUReserve(Int32(clamping: Int(bitPattern: capacity)))
                #endif
            }
        }
    }

    extension Shader.WebGPU.Heap {
        @available(*, deprecated, message: "rewrite: Heap.init(words: Cardinal(UInt(clamping: $0)))")
        @_disfavoredOverload
        public init<Count: BinaryInteger>(words capacity: Count) {
            self.init(words: Cardinal(UInt(clamping: capacity)))
        }
    }

    extension Shader.WebGPU.Heap {
        public mutating func take(_ words: Cardinal) -> UInt32? {
            let used = Int(bitPattern: top)
            let asked = Int(bitPattern: words)
            let start = (used + 63) & ~63
            let end = start + asked
            guard end <= Int(bitPattern: capacity) else { return nil }
            top = Ordinal(UInt(end))
            return UInt32(start)
        }

        @available(*, deprecated, message: "rewrite: take(Cardinal(UInt(clamping: $0)))")
        @_disfavoredOverload
        public mutating func take<Count: BinaryInteger>(_ words: Count) -> UInt32? {
            take(Cardinal(UInt(clamping: words)))
        }

        public mutating func take<Value>(_ values: [Value]) -> UInt32? {
            let words = (values.count * MemoryLayout<Value>.stride + 3) / 4
            guard let place = take(Cardinal(UInt(Swift.max(words, 1)))) else { return nil }
            Self.write(values, at: place)
            return place
        }

        public static func write<Value>(_ values: [Value], at place: UInt32) {
            #if os(WASI)
                values.withUnsafeBytes { bytes in
                    guard let base = bytes.baseAddress, unsafe !bytes.isEmpty else { return }
                    unsafe shaderWebGPUWrite(Int32(bitPattern: place), base, Int32((bytes.count + 3) / 4))
                }
            #endif
        }

        public mutating func reset(to mark: Ordinal = 0) {
            top = Swift.min(mark, top)
        }

        @available(*, deprecated, message: "rewrite: reset(to: Ordinal(UInt(clamping: $0)))")
        @_disfavoredOverload
        public mutating func reset<Position: BinaryInteger>(to mark: Position) {
            reset(to: Ordinal(UInt(clamping: mark)))
        }
    }

    extension Shader.WebGPU {
        public static func submit() {
            #if os(WASI)
                shaderWebGPUSubmit()
            #endif
        }
    }

    extension Shader.WebGPU {
        public static func show(at place: UInt32, columns: Cardinal, rows: Cardinal) {
            #if os(WASI)
                shaderWebGPUShow(Int32(bitPattern: place), Int32(clamping: Int(bitPattern: columns)), Int32(clamping: Int(bitPattern: rows)))
            #endif
        }

        @available(*, deprecated, message: "rewrite: show(at: $0, columns: Cardinal(UInt(clamping: $1)), rows: Cardinal(UInt(clamping: $2)))")
        @_disfavoredOverload
        public static func show<Count: BinaryInteger>(at place: UInt32, columns: Count, rows: Count) {
            show(at: place, columns: Cardinal(UInt(clamping: columns)), rows: Cardinal(UInt(clamping: rows)))
        }
    }
#endif
