#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Shader
    import Testing

    extension Allocations {
        struct Doubling: Shader.Kernel {
            let numbers: Shader.Buffer<Float>

            init(_ arguments: Shader.Arguments) {
                numbers = arguments[0]
            }

            func run(at place: Shader.Place) {
                numbers[Int32(bitPattern: place.column)] *= 2
            }
        }

        @Test
        func `Shader buffers, words, textures and kernels on the host`() {
            let memory = unsafe UnsafeMutableRawPointer.allocate(byteCount: 1024, alignment: 16)
            defer { unsafe memory.deallocate() }
            unsafe memory.initializeMemory(as: UInt8.self, repeating: 0, count: 1024)
            let floats = unsafe Shader.Buffer<Float>(memory)
            let words = unsafe Shader.Buffer<UInt32>(memory)
            let wides = unsafe Shader.Buffer<UInt64>(memory)
            let bytes = unsafe Shader.Buffer<UInt8>(memory)
            let integers = unsafe Shader.Buffer<Int32>(memory)
            let pairs = unsafe Shader.Buffer<SIMD2<Float>>(memory)
            let halves = unsafe Shader.Buffer<SIMD2<Float16>>(memory)
            let halfQuads = unsafe Shader.Buffer<SIMD4<Float16>>(memory)
            let shorts = unsafe Shader.Buffer<SIMD2<Int16>>(memory)
            let pixels = unsafe Shader.Buffer<SIMD4<Float>>(memory)
            let arguments = unsafe Shader.Arguments([memory])
            guard let texture = Shader.Texture(pixels, columns: 4, rows: 4) else { return }
            let surface = Shader.Surface(pixels, columns: 4)
            let place = Shader.Place(column: 1, row: 2)
            let vector = SIMD4<Float>(1, 2, 3, 4)
            let kernel = Doubling(arguments)
            var local = Shader.Local<4, Float>(0)
            Self.record("Shader.Buffer.init(_: UnsafeMutableRawPointer)", expected: 0) { Benchmark.consume(unsafe Shader.Buffer<Float>(memory)) }
            Self.record("Shader.Buffer.subscript(_:)", expected: 0) {
                floats[3] = 1.5
                Benchmark.consume(floats[3])
            }
            Self.record("Shader.Words.subscript(_:)", expected: 0) {
                words[2] = 7
                Benchmark.consume(words[2])
            }
            Self.record("Shader.Words.subscript(byte:)", expected: 0) {
                bytes[5] = 9
                Benchmark.consume(bytes[5])
            }
            Self.record("Shader.Words.subscript(wide:)", expected: 0) {
                wides[1] = 11
                Benchmark.consume(wides[1])
            }
            Self.record("Float.init(_:at:)", expected: 0) { Benchmark.consume(floats[4]) }
            Self.record("Float.write(to:at:)", expected: 0) { floats[4] = 2.5 }
            Self.record("Int32.init(_:at:)", expected: 0) { Benchmark.consume(integers[6]) }
            Self.record("Int32.write(to:at:)", expected: 0) { integers[6] = -3 }
            Self.record("UInt32.init(_:at:)", expected: 0) { Benchmark.consume(words[7]) }
            Self.record("UInt32.write(to:at:)", expected: 0) { words[7] = 3 }
            Self.record("UInt64.init(_:at:)", expected: 0) { Benchmark.consume(wides[5]) }
            Self.record("UInt64.write(to:at:)", expected: 0) { wides[5] = 4 }
            Self.record("UInt8.init(_:at:)", expected: 0) { Benchmark.consume(bytes[40]) }
            Self.record("UInt8.write(to:at:)", expected: 0) { bytes[40] = 5 }
            Self.record("SIMD2.stride", expected: 0) { Benchmark.consume(SIMD2<Float>.stride) }
            Self.record("SIMD4.stride", expected: 0) { Benchmark.consume(SIMD4<Float>.stride) }
            Self.record("SIMD2.init(_:at:)", expected: 0) { Benchmark.consume(pairs[3]) }
            Self.record("SIMD2.write(to:at:)", expected: 0) { pairs[3] = SIMD2(1, 2) }
            Self.record("SIMD4.init(_:at:)", expected: 0) { Benchmark.consume(pixels[2]) }
            Self.record("SIMD4.write(to:at:)", expected: 0) { pixels[2] = vector }
            Self.record("Shader.Component.pair(_:at:)", expected: 0) { Benchmark.consume(pairs[4]) }
            Self.record("Shader.Component.put(_:_:to:at:)", expected: 0) { pairs[4] = SIMD2(3, 4) }
            Self.record("Shader.Component.quad(_:at:)", expected: 0) { Benchmark.consume(pixels[3]) }
            Self.record("Shader.Component.put(_:_:_:_:to:at:)", expected: 0) { pixels[3] = vector }
            Self.record("Float16.pair(_:at:)", expected: 0) { Benchmark.consume(halves[8]) }
            Self.record("Float16.put(_:_:to:at:)", expected: 0) { halves[8] = SIMD2(1, 2) }
            Self.record("Float16.quad(_:at:)", expected: 0) { Benchmark.consume(halfQuads[9]) }
            Self.record("Float16.put(_:_:_:_:to:at:)", expected: 0) { halfQuads[9] = SIMD4(1, 2, 3, 4) }
            Self.record("Int16.pair(_:at:)", expected: 0) { Benchmark.consume(shorts[10]) }
            Self.record("Int16.put(_:_:to:at:)", expected: 0) { shorts[10] = SIMD2(-1, 2) }
            Self.record("Shader.Arguments.init(_:textures:)", expected: 0) {
                Benchmark.consume(unsafe Shader.Arguments([memory], textures: [texture]))
            }
            Self.record("Shader.Arguments.subscript(_:)", expected: 0) { Benchmark.consume(arguments[0] as Shader.Buffer<Float>) }
            Self.record("Shader.Arguments.texture(_:)", expected: 0) {
                Benchmark.consume(unsafe Shader.Arguments([memory], textures: [texture]).texture(0))
            }
            Self.record("Shader.Texture.init(_:columns:rows:)", expected: 0) {
                Benchmark.consume(Shader.Texture(pixels, columns: 4, rows: 4))
            }
            Self.record("Shader.Texture.read(at:)", expected: 0) { Benchmark.consume(texture.read(at: place)) }
            Self.record("Shader.Texture.write(_:at:)", expected: 0) { texture.write(vector, at: place) }
            Self.record("Shader.Texture.sample(at:)", expected: 0) { Benchmark.consume(texture.sample(at: SIMD2(1.25, 2.5))) }
            Self.record("Shader.Surface.init(_:columns:)", expected: 0) { Benchmark.consume(Shader.Surface(pixels, columns: 4)) }
            Self.record("Shader.Surface.write(_:at:)", expected: 0) { surface.write(vector, at: place) }
            Self.record("Shader.Corner.init(position:handed:)", expected: 0) {
                Benchmark.consume(Shader.Corner(position: vector, handed: Shader.Handed(first: vector)))
            }
            Self.record("Shader.Local.init(_:)", expected: 0) { Benchmark.consume(Shader.Local<4, Float>(0)) }
            Self.record("Shader.Local.subscript(_:)", expected: 0) {
                local[2] = 1.5
                Benchmark.consume(local[2])
            }
            Self.record("Shader.Kernel.run(over:)", expected: 0) { kernel.run(over: Shader.Grid(columns: 8, rows: 1)) }
        }
    }
#endif
