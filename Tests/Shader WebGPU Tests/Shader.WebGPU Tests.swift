#if WebGPU
    import Cardinal
    import Shader
    import Shader_WebGPU
    import Testing

    @Suite
    struct `Shader.WebGPU Tests` {
        @Test
        func `kernels, stages and textures keep what they were made with`() {
            let texture = Shader.WebGPU.Texture(columns: 4, rows: 3, format: .r16float)
            #expect(texture.columns == 4)
            #expect(texture.rows == 3)
            #expect(texture.format == .r16float)
            #expect(Shader.WebGPU.Texture(columns: 1, rows: 1).format == .rgba16float)
            #expect(Shader.WebGPU.Kernel(name: "blur", text: "").name == "blur")
            #expect(Shader.WebGPU.Stage(vertex: "corner", text: "", fragment: "pixel", text: "", format: nil).name == "pixel")
        }

        #if !os(WASI)
            @Test
            func `off the web a whole frame runs without a page and its reading lands at once with nothing`() async {
                var heap = Shader.WebGPU.Heap(words: 64)
                let texture = Shader.WebGPU.Texture(columns: 4, rows: 4)
                let kernel = Shader.WebGPU.Kernel(name: "blur", text: "")
                let stage = Shader.WebGPU.Stage(vertex: "corner", text: "", fragment: "pixel", text: "", format: .rgba16float)
                let base = heap.take([1, 2, 3] as [UInt32])
                #expect(base == 0)
                kernel.dispatch(columns: 4, rows: 4, bases: [0], textures: [texture])
                Shader.WebGPU.Pass.begin(texture, clear: .zero)
                stage.draw(vertices: 3, bases: [0], textures: [texture, nil])
                Shader.WebGPU.Pass.end()
                Shader.WebGPU.submit()
                Shader.WebGPU.show(at: 0, columns: 4, rows: 4)
                texture.release()
                await confirmation { landed in
                    Shader.WebGPU.read(at: 0, words: 3) { words in
                        #expect(words == nil)
                        landed()
                    }
                }
            }
        #endif
    }
#endif
