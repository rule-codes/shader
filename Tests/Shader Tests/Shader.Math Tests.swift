import Shader
import Testing

@Suite
struct `Shader.Math Tests` {
    @Test
    func `each function gives its known value`() {
        #expect(abs(Shader.Math.exp(1) - 2.718_281_8) < 1e-6)
        #expect(abs(Shader.Math.sin(.pi / 6) - 0.5) < 1e-6)
        #expect(abs(Shader.Math.cos(.pi / 3) - 0.5) < 1e-6)
        #expect(Shader.Math.pow(2, 10) == 1024)
    }

    @Test
    func `the angle is taken from y first, over the whole circle`() {
        #expect(abs(Shader.Math.atan2(1, 0) - .pi / 2) < 1e-6)
        #expect(abs(Shader.Math.atan2(1, -1) - 3 * .pi / 4) < 1e-6)
        #expect(abs(Shader.Math.atan2(-1, -1) + 3 * .pi / 4) < 1e-6)
    }
}
