#if WebGPU
    public import Cardinal
    public import Ordinal
    public import Shader

    extension Shader.WebGPU {
        /// The one array of words every kernel's buffers lie in, as places handed out in turn: what a frame takes is
        /// given back all at once by `reset(to:)`, and what lies below a mark stays from frame to frame.
        public struct Heap: Sendable {
            /// The words the page holds.
            public private(set) var capacity: Cardinal
            /// The first word not handed out.
            public private(set) var top: Ordinal = 0

            /// A heap of so many words, held by the page.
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
        /// The place of a buffer of so many words, each buffer beginning at a multiple of 64 words; nil where the
        /// heap is full.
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

        /// A buffer holding a copy of some values, written by the page before the commands submitted next run.
        public mutating func take<Value>(_ values: [Value]) -> UInt32? {
            let words = (values.count * MemoryLayout<Value>.stride + 3) / 4
            guard let place = take(Cardinal(UInt(Swift.max(words, 1)))) else { return nil }
            Self.write(values, at: place)
            return place
        }

        /// Writes values at a place, before the commands submitted next run.
        public static func write<Value>(_ values: [Value], at place: UInt32) {
            #if os(WASI)
                values.withUnsafeBytes { bytes in
                    guard let base = bytes.baseAddress, unsafe !bytes.isEmpty else { return }
                    unsafe shaderWebGPUWrite(Int32(bitPattern: place), base, Int32((bytes.count + 3) / 4))
                }
            #endif
        }

        /// Gives back every place handed out above a mark.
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
        /// Sends the dispatches made since the last send, and the writes before them, to the GPU.
        public static func submit() {
            #if os(WASI)
                shaderWebGPUSubmit()
            #endif
        }
    }

    extension Shader.WebGPU {
        /// Draws encoded pixels that lie on the heap into the page's canvas, for the frame the page is in, after every
        /// command sent before: `columns` by `rows` pixels from a place, a word each, with blue in its lowest byte,
        /// then green, red and alpha, the colours already multiplied by the alpha where the canvas is not opaque.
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
