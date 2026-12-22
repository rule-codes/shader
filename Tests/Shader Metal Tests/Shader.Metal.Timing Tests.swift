#if Cardinal
    import Cardinal
    import Shader
    import Shader_Metal
    import Testing

    @Suite
    struct `Shader.Metal.Timing Tests` {
        @Test
        func `timing counts each kernel's runs and seconds, the longest first`() {
            let timing = Shader.Metal.Timing()
            timing.record("copy", seconds: 0.25)
            timing.record("paint", seconds: 0.5)
            timing.record("paint", seconds: 1)
            #expect(timing.entries == [.init(name: "paint", count: 2, seconds: 1.5), .init(name: "copy", count: 1, seconds: 0.25)])
            #expect(
                timing.report == """
                    kernel\truns\tseconds\tms a run\tshare
                    paint\t2\t1.500\t750.000\t85.7%
                    copy\t1\t0.250\t250.000\t14.3%

                    """
            )
        }

        @Test
        func `a timing without a run reports its heading only`() {
            let timing = Shader.Metal.Timing()
            #expect(timing.entries.isEmpty)
            #expect(timing.report == "kernel\truns\tseconds\tms a run\tshare\n")
        }
    }
#endif
