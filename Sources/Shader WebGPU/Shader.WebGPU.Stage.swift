#if WebGPU
    public import Cardinal
    public import Shader

    extension Shader.WebGPU {
        public struct Stage: Sendable, Hashable {
            public let name: Swift.String

            let handle: Int32
        }
    }

    extension Shader.WebGPU.Stage {
        public init(
            vertex: Swift.String,
            text vertexText: Swift.String,
            fragment: Swift.String,
            text fragmentText: Swift.String,
            format: Shader.WebGPU.Texture.Format?,
            blend: Shader.WebGPU.Blend = .replace
        ) {
            name = fragment
            #if os(WASI)
                let state: [Int32] = [
                    format?.rawValue ?? -1,
                    blend.color.operation.rawValue, blend.color.source.rawValue, blend.color.target.rawValue,
                    blend.alpha.operation.rawValue, blend.alpha.source.rawValue, blend.alpha.target.rawValue,
                ]
                let texts = [vertex, vertexText, fragment, fragmentText].map { Swift.Array($0.utf8) }
                let all = Swift.Array(texts.joined())
                let counts = texts.map { Int32($0.count) }
                handle = all.withUnsafeBufferPointer { all in
                    counts.withUnsafeBufferPointer { counts in
                        state.withUnsafeBufferPointer { state in
                            guard let allBase = all.baseAddress, let countsBase = counts.baseAddress, let stateBase = state.baseAddress else { return -1 }
                            return unsafe shaderWebGPUStage(allBase, countsBase, stateBase)
                        }
                    }
                }
            #else
                handle = -1
            #endif
        }

        public func draw(
            vertices: Cardinal,
            instances: Cardinal = 1,
            bases: [UInt32],
            textures: [Shader.WebGPU.Texture?] = [],
            within: SIMD4<Int32>? = nil
        ) {
            guard vertices > .zero, instances > .zero else { return }
            #if os(WASI)
                var all = [UInt32](repeating: 0, count: 32)
                for (number, base) in bases.prefix(32).enumerated() { all[number] = base }
                let handles = Shader.WebGPU.handles(textures)
                let area = within ?? SIMD4(-1, -1, -1, -1)
                let counts: [Int32] = [
                    Int32(clamping: Int(bitPattern: vertices)), Int32(clamping: Int(bitPattern: instances)), area.x, area.y, area.z, area.w,
                ]
                all.withUnsafeBufferPointer { words in
                    handles.withUnsafeBufferPointer { handles in
                        counts.withUnsafeBufferPointer { counts in
                            guard let countsBase = counts.baseAddress, let wordsBase = words.baseAddress, let handlesBase = handles.baseAddress else { return }
                            unsafe shaderWebGPUDraw(handle, countsBase, wordsBase, handlesBase)
                        }
                    }
                }
            #endif
        }

        @available(*, deprecated, message: "Pass the counts as Cardinal: draw(vertices: Cardinal(UInt(clamping: vertices)), instances: Cardinal(UInt(clamping: instances)), ...)")
        @_disfavoredOverload
        public func draw<Count: BinaryInteger>(
            vertices: Count,
            instances: Count = 1,
            bases: [UInt32],
            textures: [Shader.WebGPU.Texture?] = [],
            within: SIMD4<Int32>? = nil
        ) {
            draw(
                vertices: Cardinal(UInt(clamping: vertices)),
                instances: Cardinal(UInt(clamping: instances)),
                bases: bases,
                textures: textures,
                within: within
            )
        }
    }
#endif
