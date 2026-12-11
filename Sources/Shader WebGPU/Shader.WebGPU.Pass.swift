#if WebGPU
    public import Shader

    extension Shader.WebGPU {
        public enum Pass {}
    }

    extension Shader.WebGPU.Pass {
        public static func begin(_ target: Shader.WebGPU.Texture?, clear: SIMD4<Float>? = nil) {
            #if os(WASI)
                let color = clear ?? .zero
                shaderWebGPUBegin(target?.handle ?? -1, clear == nil ? 0 : 1, color.x, color.y, color.z, color.w)
            #endif
        }

        public static func end() {
            #if os(WASI)
                shaderWebGPUEnd()
            #endif
        }
    }
#endif
