#if WebGPU
    public import Shader

    extension Shader.WebGPU.Texture {
        /// What a texel holds.
        public enum Format: Int32, Sendable, Hashable, CaseIterable {
            /// Four half floats. A kernel can write such a texture.
            case rgba16float = 0
            /// One half float, read as red.
            case r16float = 1
            /// Four bytes, each a share of one.
            case rgba8unorm = 2
            /// Two half floats, read as red and green.
            case rg16float = 3
        }
    }
#endif
