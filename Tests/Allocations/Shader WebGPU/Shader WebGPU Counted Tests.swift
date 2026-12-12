#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Ordinal
    import Shader
    import Shader_WebGPU
    import Testing

    extension Allocations {
        @Test
        func `WebGPU heap, kernels, stages and textures off the web`() {
            let part = Shader.WebGPU.Blend.Part(source: .one, target: .zero)
            let kernel = Shader.WebGPU.Kernel(name: "double", text: "")
            let stage = Shader.WebGPU.Stage(vertex: "corner", text: "", fragment: "pixel", text: "", format: nil)
            let texture = Shader.WebGPU.Texture(columns: 4, rows: 4)
            let values: [UInt32] = [1, 2, 3]
            let bases: [UInt32] = [0, 64]
            var heap = Shader.WebGPU.Heap(words: 4096)
            Self.record("Shader.WebGPU.Blend.Part.init(_:source:target:)", expected: 0) {
                Benchmark.consume(Shader.WebGPU.Blend.Part(source: .one, target: .zero))
            }
            Self.record("Shader.WebGPU.Blend.init(_:source:target:)", expected: 0) {
                Benchmark.consume(Shader.WebGPU.Blend(source: .one, target: .one))
            }
            Self.record("Shader.WebGPU.Blend.init(color:alpha:)", expected: 0) {
                Benchmark.consume(Shader.WebGPU.Blend(color: part, alpha: part))
            }
            Self.record("Shader.WebGPU.Heap.init(words:)", expected: 0) { Benchmark.consume(Shader.WebGPU.Heap(words: 4096)) }
            Self.record("Shader.WebGPU.Heap.take(_:)", expected: 0) {
                heap.reset()
                Benchmark.consume(heap.take(Cardinal(16)))
            }
            Self.record("Shader.WebGPU.Heap.take(_:) values", expected: 0) {
                heap.reset()
                Benchmark.consume(heap.take(values))
            }
            Self.record("Shader.WebGPU.Heap.reset(to:)", expected: 0) { heap.reset(to: 0) }
            Self.record("Shader.WebGPU.Heap.write(_:at:)", expected: 0) { Shader.WebGPU.Heap.write(values, at: 64) }
            Self.record("Shader.WebGPU.Kernel.init(name:text:)", expected: 0) {
                Benchmark.consume(Shader.WebGPU.Kernel(name: "double", text: ""))
            }
            Self.record("Shader.WebGPU.Kernel.dispatch(columns:rows:bases:textures:)", expected: 0) {
                kernel.dispatch(columns: 8, rows: 8, bases: bases, textures: [texture])
            }
            Self.record("Shader.WebGPU.Stage.init(vertex:text:fragment:text:format:blend:)", expected: 0) {
                Benchmark.consume(Shader.WebGPU.Stage(vertex: "corner", text: "", fragment: "pixel", text: "", format: nil))
            }
            Self.record("Shader.WebGPU.Stage.draw(vertices:instances:bases:textures:within:)", expected: 0) {
                stage.draw(vertices: 3, bases: bases, textures: [texture])
            }
            Self.record("Shader.WebGPU.Texture.init(columns:rows:format:)", expected: 0) {
                Benchmark.consume(Shader.WebGPU.Texture(columns: 4, rows: 4))
            }
            Self.record("Shader.WebGPU.Texture.release()", expected: 0) { texture.release() }
            Self.record("Shader.WebGPU.Pass.begin(_:clear:)", expected: 0) { Shader.WebGPU.Pass.begin(texture, clear: .zero) }
            Self.record("Shader.WebGPU.Pass.end()", expected: 0) { Shader.WebGPU.Pass.end() }
            Self.record("Shader.WebGPU.submit()", expected: 0) { Shader.WebGPU.submit() }
            Self.record("Shader.WebGPU.show(at:columns:rows:)", expected: 0) { Shader.WebGPU.show(at: 0, columns: 4, rows: 4) }
            Self.record("Shader.WebGPU.read(at:words:_:)", expected: 0) { Shader.WebGPU.read(at: 0, words: 4) { _ in } }
        }
    }
#endif
