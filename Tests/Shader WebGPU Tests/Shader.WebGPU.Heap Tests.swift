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

        @Test
        func `a piece larger than any heap is refused, and one that ends the heap leaves room for none`() {
            var heap = Shader.WebGPU.Heap(words: 256)
            #expect(heap.take(Cardinal(UInt.max)) == nil)
            #expect(heap.top == 0)
            var whole = Shader.WebGPU.Heap(words: Cardinal(UInt.max))
            #expect(whole.take(Cardinal(UInt.max)) == 0)
            #expect(whole.take(1) == nil)
            #expect(whole.take(0) == nil)
        }

        @Test
        func `a piece whose start no 32-bit place can name is refused`() {
            var heap = Shader.WebGPU.Heap(words: Cardinal(UInt.max))
            #expect(heap.take(Cardinal(UInt(UInt32.max) - 63)) == 0)
            #expect(heap.take(1) == UInt32.max - 63)
            #expect(heap.take(1) == nil)
        }

        @Test
        func `values larger than the heap has left take nothing, and a last piece may fill it`() {
            var heap = Shader.WebGPU.Heap(words: 66)
            #expect(heap.take([UInt8](repeating: 1, count: 4)) == 0)
            #expect(heap.take([UInt32](repeating: 1, count: 3)) == nil)
            #expect(heap.take([UInt32](repeating: 1, count: 2)) == 64)
            #expect(heap.top == 66)
        }
    }
#endif
