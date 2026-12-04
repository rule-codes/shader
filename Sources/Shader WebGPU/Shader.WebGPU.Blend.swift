#if WebGPU
    public import Shader

    extension Shader.WebGPU {
        /// How a stage's colour meets what its target holds: for the colours and for the alpha, each the stage's value
        /// times one factor, and the target's times another, added, subtracted, or the lesser or greater of the two.
        public struct Blend: Sendable, Hashable {
            public var color: Part
            public var alpha: Part

            public init(color: Part, alpha: Part) {
                self.color = color
                self.alpha = alpha
            }

            /// The same for the colours and the alpha.
            public init(_ operation: Operation = .add, source: Factor, target: Factor) {
                color = Part(operation, source: source, target: target)
                alpha = color
            }
        }
    }

    extension Shader.WebGPU.Blend {
        /// The stage's colour takes the target's place.
        public static let replace = Self(source: .one, target: .zero)

        /// The stage's colour, already multiplied by its alpha, over the target's.
        public static let over = Self(source: .one, target: .sourceAlphaLeft)

        /// The stage's colour added to the target's.
        public static let sum = Self(source: .one, target: .one)

        /// The greater of the stage's colour and the target's.
        public static let most = Self(.most, source: .one, target: .one)
    }
#endif
