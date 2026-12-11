extension Shader {
    public protocol Fragment {
        init(_ arguments: Shader.Arguments)

        func run(at point: SIMD2<Float>, _ handed: Shader.Handed) -> SIMD4<Float>
    }
}
