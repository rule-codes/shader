#if WebGPU
    public import Shader

    extension Shader.WebGPU.Blend {
        /// The factors and the operation for the colours, or for the alpha.
        public struct Part: Sendable, Hashable {
            public var operation: Operation
            public var source: Factor
            public var target: Factor

            public init(_ operation: Operation = .add, source: Factor, target: Factor) {
                self.operation = operation
                self.source = source
                self.target = target
            }
        }
    }
#endif
