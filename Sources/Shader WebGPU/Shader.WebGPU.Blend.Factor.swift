#if WebGPU
    public import Shader

    extension Shader.WebGPU.Blend {
        /// What a value is multiplied by.
        public enum Factor: Int32, Sendable, Hashable, CaseIterable {
            case zero = 0
            case one = 1
            case source = 2
            case sourceLeft = 3
            case sourceAlpha = 4
            case sourceAlphaLeft = 5
            case target = 6
            case targetLeft = 7
            case targetAlpha = 8
            case targetAlphaLeft = 9
        }
    }
#endif
