#if WebGPU
    public import Cardinal
    public import Shader

    extension Shader.WebGPU {
        /// A texture the page holds: a stage draws into it, and a stage or a kernel reads it at the number it is bound
        /// at.
        public struct Texture: Sendable, Hashable {
            public let columns: Int
            public let rows: Int
            public let format: Format

            /// The page's number for the texture.
            let handle: Int32
        }
    }

    extension Shader.WebGPU.Texture {
        /// A texture of so many columns and rows, made by the page.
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

        /// Gives the texture's memory back, once every command sent before has run. It is not used after.
        public func release() {
            #if os(WASI)
                shaderWebGPURelease(handle)
            #endif
        }
    }

    extension Shader.WebGPU {
        /// The handles of textures by the number each is bound at, eight of them, -1 where none is.
        static func handles(_ textures: [Texture?]) -> [Int32] {
            var all = [Int32](repeating: -1, count: 8)
            for (number, texture) in textures.prefix(8).enumerated() { all[number] = texture?.handle ?? -1 }
            return all
        }
    }
#endif
