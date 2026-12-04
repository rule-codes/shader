#if WebGPU
    public import Shader

    extension Shader.WebGPU.Blend {
        /// What is done with the two products. The lesser and the greater take the values themselves, with both factors
        /// one.
        public enum Operation: Int32, Sendable, Hashable, CaseIterable {
            case add = 0
            case subtract = 1
            case reverse = 2
            case least = 3
            case most = 4
        }
    }
#endif
