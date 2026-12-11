#if WebGPU
    public import Shader

    extension Shader.WebGPU {
        public struct Blend: Sendable, Hashable {
            public var color: Part
            public var alpha: Part

            public init(color: Part, alpha: Part) {
                self.color = color
                self.alpha = alpha
            }

            public init(_ operation: Operation = .add, source: Factor, target: Factor) {
                color = Part(operation, source: source, target: target)
                alpha = color
            }
        }
    }

    extension Shader.WebGPU.Blend {
        public static let replace = Self(source: .one, target: .zero)

        public static let over = Self(source: .one, target: .sourceAlphaLeft)

        public static let sum = Self(source: .one, target: .one)

        public static let most = Self(.most, source: .one, target: .one)
    }
#endif
