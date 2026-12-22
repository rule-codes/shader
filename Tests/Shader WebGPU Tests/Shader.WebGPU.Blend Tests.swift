#if WebGPU
    import Shader
    import Shader_WebGPU
    import Testing

    @Suite
    struct `Shader.WebGPU.Blend Tests` {
        typealias Blend = Shader.WebGPU.Blend

        @Test
        func `one rule blends color and alpha alike, and two rules stay apart`() {
            let part = Blend.Part(.subtract, source: .source, target: .target)
            let alike = Blend(.subtract, source: .source, target: .target)
            #expect(alike == Blend(color: part, alpha: part))
            let apart = Blend(color: part, alpha: Blend.Part(source: .one, target: .zero))
            #expect(apart.color == part)
            #expect(apart.alpha.operation == .add)
        }

        @Test
        func `the named blends are for colors that already hold their alpha`() {
            #expect(Blend.replace.color == Blend.Part(.add, source: .one, target: .zero))
            #expect(Blend.over.color == Blend.Part(.add, source: .one, target: .sourceAlphaLeft))
            #expect(Blend.sum.color == Blend.Part(.add, source: .one, target: .one))
            #expect(Blend.most.color == Blend.Part(.most, source: .one, target: .one))
        }
    }
#endif
