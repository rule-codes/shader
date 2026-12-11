#if WebGPU
    public import Cardinal
    public import Shader

    extension Shader.WebGPU {
        public struct Texture: Sendable, Hashable {
            public let columns: Int
            public let rows: Int
            public let format: Format

            let handle: Int32
        }
    }

    extension Shader.WebGPU.Texture {
        public init(columns: Cardinal, rows: Cardinal, format: Format = .rgba16float) {
            self.columns = Int(bitPattern: columns)
            self.rows = Int(bitPattern: rows)
            self.format = format
            #if os(WASI)
                handle = shaderWebGPUTexture(Int32(clamping: self.columns), Int32(clamping: self.rows), format.rawValue)
            #else
                handle = -1
            #endif
        }

        @available(*, deprecated, message: "rewrite: Texture.init(columns: Cardinal(UInt(clamping: $0)), rows: Cardinal(UInt(clamping: $1)), format: $2)")
        @_disfavoredOverload
        public init<Count: BinaryInteger>(columns: Count, rows: Count, format: Format) {
            self.init(columns: Cardinal(UInt(clamping: columns)), rows: Cardinal(UInt(clamping: rows)), format: format)
        }

        @available(*, deprecated, message: "rewrite: Texture.init(columns: Cardinal(UInt(clamping: $0)), rows: Cardinal(UInt(clamping: $1)))")
        @_disfavoredOverload
        public init<Count: BinaryInteger>(columns: Count, rows: Count) {
            self.init(columns: Cardinal(UInt(clamping: columns)), rows: Cardinal(UInt(clamping: rows)))
        }

        public func release() {
            #if os(WASI)
                shaderWebGPURelease(handle)
            #endif
        }
    }

    extension Shader.WebGPU {
        static func handles(_ textures: [Texture?]) -> [Int32] {
            var all = [Int32](repeating: -1, count: 8)
            for (number, texture) in textures.prefix(8).enumerated() { all[number] = texture?.handle ?? -1 }
            return all
        }
    }
#endif
