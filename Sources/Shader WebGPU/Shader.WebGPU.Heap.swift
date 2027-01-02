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
                    shaderWebGPUReserve(Int32(clamping: Int(clamping: capacity)))
                #endif
            }
        }
    }

    extension Shader.WebGPU.Heap {
        public mutating func take(_ words: Cardinal) -> UInt32? {
            let used = UInt(bitPattern: Int(bitPattern: top))
            let asked = UInt(bitPattern: Int(bitPattern: words))
            let capacity = UInt(bitPattern: Int(bitPattern: capacity))
            let start = (used &+ 63) & ~63
            guard start >= used, start <= capacity, asked <= capacity - start, let place = UInt32(exactly: start) else { return nil }
            top = Ordinal(start &+ asked)
            return place
        }

        public mutating func take<Value>(_ values: [Value]) -> UInt32? {
            let words = (values.count &* MemoryLayout<Value>.stride &+ 3) / 4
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
    }

    extension Shader.WebGPU.Heap: Swift.Hashable {}
#endif
