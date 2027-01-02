public import Shader

extension Shader {
    public enum Laws {}
}

extension Shader.Laws {
    public static func word<W: Shader.Word>(_: W.Type, keeps bits: UInt32) -> Bool {
        W(word: bits).word == bits
    }

    public static func element<E: Shader.Element>(_ element: E) -> Bool {
        let stride = Int(E.stride)
        guard stride > 0 else { return false }
        return unsafe scratch(of: stride * 3) { memory in
            let buffer = unsafe Shader.Buffer<E>(memory)
            buffer[0] = element
            buffer[1] = buffer[0]
            let bytes = unsafe [UInt8](UnsafeRawBufferPointer(start: memory, count: stride * 3))
            return bytes[0..<stride].elementsEqual(bytes[stride..<stride * 2])
                && bytes[(stride * 2)...].allSatisfy { $0 == filler }
        }
    }

    public static func components<C: Shader.Component>(_ x: C, _ y: C, _ z: C, _ w: C) -> Bool {
        let width = Int(C.width)
        guard width > 0 else { return false }
        return unsafe scratch(of: width * 12) { memory in
            let words = unsafe Shader.Buffer<Window>(memory)[0].words
            let second = C.width &* 4
            C.put(x, y, z, w, to: words, at: 0)
            let quad = C.quad(words, at: 0)
            C.put(quad.x, quad.y, quad.z, quad.w, to: words, at: second)
            let pair = C.pair(words, at: 0)
            C.put(pair.x, pair.y, to: words, at: C.width &* 8)
            let bytes = unsafe [UInt8](UnsafeRawBufferPointer(start: memory, count: width * 12))
            return bytes[0..<width * 4].elementsEqual(bytes[width * 4..<width * 8])
                && bytes[0..<width * 2].elementsEqual(bytes[width * 8..<width * 10])
                && bytes[(width * 10)...].allSatisfy { $0 == filler }
        }
    }

    public static func kernel<K: Shader.Kernel>(
        _: K.Type,
        over grid: Shader.Grid,
        buffers: [[UInt8]],
        textures: [Shader.Texture] = []
    ) -> Bool {
        let forward = run(K.self, buffers: buffers, textures: textures) { $0.run(over: grid) }
        let backward = run(K.self, buffers: buffers, textures: textures) { kernel in
            for row in (0..<grid.rows).reversed() {
                for column in (0..<grid.columns).reversed() {
                    kernel.run(at: Shader.Place(column: column, row: row))
                }
            }
        }
        return forward == backward
    }

    public static func vertex<V: Shader.Vertex>(_ vertex: V, at index: UInt32, instance: UInt32) -> Bool {
        let first = vertex.run(vertex: index, instance: instance)
        let again = vertex.run(vertex: index, instance: instance)
        return bits(first.position) == bits(again.position)
            && bits(first.handed.first) == bits(again.handed.first)
            && bits(first.handed.second) == bits(again.handed.second)
            && first.handed.flat == again.handed.flat
    }

    public static func fragment<F: Shader.Fragment>(
        _ fragment: F,
        at point: SIMD2<Float>,
        _ handed: Shader.Handed = .init()
    ) -> Bool {
        bits(fragment.run(at: point, handed)) == bits(fragment.run(at: point, handed))
    }

    private static var filler: UInt8 { 0xA5 }

    private static func bits(_ value: SIMD4<Float>) -> SIMD4<UInt32> {
        SIMD4(value.x.bitPattern, value.y.bitPattern, value.z.bitPattern, value.w.bitPattern)
    }

    private static func scratch<Result>(of count: Int, _ body: (UnsafeMutableRawPointer) -> Result) -> Result {
        let memory = UnsafeMutableRawPointer.allocate(byteCount: count, alignment: 16)
        defer { unsafe memory.deallocate() }
        unsafe memory.initializeMemory(as: UInt8.self, repeating: filler, count: count)
        return unsafe body(memory)
    }

    private static func run<K: Shader.Kernel>(
        _: K.Type,
        buffers: [[UInt8]],
        textures: [Shader.Texture],
        _ body: (K) -> Void
    ) -> [[UInt8]] {
        let memories = unsafe buffers.map { buffer in
            let memory = UnsafeMutableRawPointer.allocate(byteCount: buffer.count, alignment: 16)
            unsafe UnsafeMutableRawBufferPointer(start: memory, count: buffer.count).copyBytes(from: buffer)
            return unsafe memory
        }
        defer { for unsafe memory in unsafe memories { unsafe memory.deallocate() } }
        body(unsafe K(Shader.Arguments(memories, textures: textures)))
        return unsafe zip(memories, buffers).map { memory, buffer in
            unsafe [UInt8](UnsafeRawBufferPointer(start: memory, count: buffer.count))
        }
    }
}

private struct Window: Shader.Element {
    let words: Shader.Words

    static var stride: Int32 { 0 }

    init(_ words: Shader.Words, at _: Int32) {
        self.words = words
    }

    func write(to _: Shader.Words, at _: Int32) {}
}
