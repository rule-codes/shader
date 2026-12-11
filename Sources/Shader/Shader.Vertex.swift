extension Shader {
    public protocol Vertex {
        init(_ arguments: Shader.Arguments)

        func run(vertex: UInt32, instance: UInt32) -> Shader.Corner
    }
}
