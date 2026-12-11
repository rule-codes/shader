#if WebGPU
    public import Shader

    extension Shader.WebGPU.Texture {
        public enum Format: Int32, Sendable, Hashable, CaseIterable {
            case rgba16float = 0
            case r16float = 1
            case rgba8unorm = 2
            case rg16float = 3
        }
    }
#endif
