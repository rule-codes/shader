#if WebGPU
    import Cardinal
    import Ordinal
    import Shader
    import Shader_WebGPU
    import Testing

    @Suite
    struct `Shader.WebGPU.Heap Tests` {
        @Test
        func `each piece starts at a multiple of 64 words, until the heap is full`() {
            var heap = Shader.WebGPU.Heap(words: 128)
            #expect(heap.capacity == 128)
            #expect(heap.take(1) == 0)
            #expect(heap.top == 1)
            #expect(heap.take(65) == nil)
            #expect(heap.top == 1)
            #expect(heap.take(64) == 64)
            #expect(heap.take(1) == nil)
        }

        @Test
        func `values take the words that hold their bytes, and an empty list takes one`() {
            var heap = Shader.WebGPU.Heap(words: 256)
            #expect(heap.take([UInt8](repeating: 1, count: 5)) == 0)
            #expect(heap.top == 2)
            #expect(heap.take([UInt32]()) == 64)
            #expect(heap.top == 65)
            #expect(heap.take([UInt64](repeating: 1, count: 65)) == nil)
            #expect(heap.top == 65)
        }

        @Test
        func `a reset goes back to its mark and never forward`() {
            var heap = Shader.WebGPU.Heap(words: 256)
            #expect(heap.take(10) == 0)
            let mark = heap.top
            #expect(heap.take(10) == 64)
            heap.reset(to: mark)
            #expect(heap.top == mark)
            heap.reset(to: 200)
            #expect(heap.top == mark)
            heap.reset()
            #expect(heap.top == 0)
        }
    }
#endif
