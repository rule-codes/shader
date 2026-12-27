#if WebGPU
    public import Cardinal
    public import Shader

    extension Shader.WebGPU {
        public struct Kernel: Sendable, Hashable {
            public let name: Swift.String
            let handle: Int32
        }
    }

    extension Shader.WebGPU.Kernel {
        public init(name: Swift.String, text: Swift.String) {
            self.name = name
            #if os(WASI)
                var name = name
                var text = text
                handle = name.withUTF8 { named in
                    text.withUTF8 { written in
                        guard let namedBase = named.baseAddress, let writtenBase = written.baseAddress else { return -1 }
                        return unsafe shaderWebGPUKernel(namedBase, Int32(named.count), writtenBase, Int32(written.count))
                    }
                }
            #else
                handle = -1
            #endif
        }

        public func dispatch(columns: Cardinal, rows: Cardinal, bases: [UInt32], textures: [Shader.WebGPU.Texture?] = []) {
            #if os(WASI)
                guard columns > .zero, rows > .zero else { return }
                var all = [UInt32](repeating: 0, count: 32)
                for (number, base) in bases.prefix(32).enumerated() { all[number] = base }
                let handles = Shader.WebGPU.handles(textures)
                all.withUnsafeBufferPointer { words in
                    handles.withUnsafeBufferPointer { handles in
                        guard let wordsBase = words.baseAddress, let handlesBase = handles.baseAddress else { return }
                        unsafe shaderWebGPUDispatch(
                            handle,
                            Int32(clamping: Int(bitPattern: columns)),
                            Int32(clamping: Int(bitPattern: rows)),
                            wordsBase,
                            handlesBase
                        )
                    }
                }
            #endif
        }
    }
#endif
