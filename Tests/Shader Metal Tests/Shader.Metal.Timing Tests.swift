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

        @Test
        func `runs that took no time have no share, and a small fraction keeps its zeros and its sign`() {
            let still = Shader.Metal.Timing()
            still.record("still", seconds: 0)
            #expect(still.report == "kernel\truns\tseconds\tms a run\tshare\nstill\t1\t0.000\t0.000\t0.0%\n")
            let back = Shader.Metal.Timing()
            back.record("back", seconds: -0.0625)
            back.record("on", seconds: 0.0703125)
            #expect(
                back.report == """
                    kernel\truns\tseconds\tms a run\tshare
                    on\t1\t0.070\t70.313\t900.0%
                    back\t1\t-0.063\t-62.500\t-800.0%

                    """
            )
        }

        @Test
        func `seconds past every whole number of thousandths, and seconds that are no number, are written as they are`() {
            let long = Shader.Metal.Timing()
            long.record("long", seconds: 1e300)
            #expect(long.report == "kernel\truns\tseconds\tms a run\tshare\nlong\t1\t1e+300\t1e+303\t100.0%\n")
            let none = Shader.Metal.Timing()
            none.record("none", seconds: .nan)
            #expect(none.report == "kernel\truns\tseconds\tms a run\tshare\nnone\t1\tnan\tnan\t0.0%\n")
        }
    }
#endif
