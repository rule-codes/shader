#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Shader
    import Shader_Metal
    import Testing

    extension Allocations {
        @Test
        func `Metal timing`() {
            let timing = Shader.Metal.Timing()
            timing.record("double", seconds: 0.002)
            timing.record("blur", seconds: 0.004)
            Self.record("Shader.Metal.Timing.init()", expected: 0) { Benchmark.consume(Shader.Metal.Timing()) }
            Self.record("Shader.Metal.Timing.record(_:seconds:)", expected: 0) { timing.record("double", seconds: 0.001) }
            Self.record("Shader.Metal.Timing.entries", expected: 1) { Benchmark.consume(timing.entries) }
            Self.record("Shader.Metal.Timing.report", expected: 7) { Benchmark.consume(timing.report) }
            Self.record("Shader.Metal.Timing.Entry.init(name:count:seconds:)", expected: 0) {
                Benchmark.consume(Shader.Metal.Timing.Entry(name: "double", count: 2, seconds: 0.5))
            }
        }
    }
#endif
