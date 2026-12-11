extension Shader {
    public protocol Element {
        static var stride: Int32 { get }

        init(_ words: Shader.Words, at offset: Int32)

        func write(to words: Shader.Words, at offset: Int32)
    }
}
