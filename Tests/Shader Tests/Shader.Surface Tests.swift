import Shader
import Testing

@Suite
struct `Shader.Surface Tests` {
    @Test
    func `a surface is written row by row`() {
        var pixels = [SIMD4<Float>](repeating: .zero, count: 6)
        pixels.withUnsafeMutableBytes { pixels in
            let surface = unsafe Shader.Surface(Shader.Buffer(pixels.baseAddress!), columns: 3)
            surface.write(SIMD4(1, 2, 3, 4), at: .init(column: 2, row: 1))
            surface.write(SIMD4(5, 6, 7, 8), at: .init(column: 1, row: 0))
        }
        #expect(pixels == [.zero, SIMD4(5, 6, 7, 8), .zero, .zero, .zero, SIMD4(1, 2, 3, 4)])
    }
}
