import Shader
import Shader_Test_Support
import Testing

private struct Doubling: Shader.Kernel {
    let from: Shader.Buffer<Float>
    let to: Shader.Buffer<Float>

    init(_ arguments: Shader.Arguments) {
        from = arguments[0]
        to = arguments[1]
    }

    func run(at place: Shader.Place) {
        let index = Int32(place.row &* 4 &+ place.column)
        to[index] = from[index] * 2
    }
}

private struct Corners: Shader.Vertex, Shader.Fragment {
    init(_: Shader.Arguments) {}

    func run(vertex: UInt32, instance: UInt32) -> Shader.Corner {
        .init(position: SIMD4(Float(vertex), Float(instance), 0, 1))
    }

    func run(at point: SIMD2<Float>, _ handed: Shader.Handed) -> SIMD4<Float> {
        SIMD4(point.x, point.y, handed.first.x, 1)
    }
}

@Suite struct `Shader.Laws Tests` {
    @Test(arguments: [UInt32(0), 1, 0x7FC0_0001, 0x8000_0000, .max])
    func `a word keeps its bits`(bits: UInt32) {
        #expect(Shader.Laws.word(Float.self, keeps: bits))
        #expect(Shader.Laws.word(Int32.self, keeps: bits))
        #expect(Shader.Laws.word(UInt32.self, keeps: bits))
    }

    @Test func `an element is read back as written, within its stride`() {
        #expect(Shader.Laws.element(Float(1.5)))
        #expect(Shader.Laws.element(Int32(-3)))
        #expect(Shader.Laws.element(UInt32.max))
        #expect(Shader.Laws.element(UInt64.max - 1))
        #expect(Shader.Laws.element(UInt8(7)))
        #expect(Shader.Laws.element(SIMD2<Float>(1, -2)))
        #expect(Shader.Laws.element(SIMD4<Float16>(1, -2, 3, -4)))
    }

    @Test func `components are read back as put`() {
        #expect(Shader.Laws.components(Float(1), -2, 3.5, .infinity))
        #expect(Shader.Laws.components(Float16(1), -2, 3.5, .infinity))
        #expect(Shader.Laws.components(Int16(1), -2, .max, .min))
    }

    @Test func `a kernel's places do not depend on their order`() {
        let from = (0..<16).map { UInt8($0) }
        let to = [UInt8](repeating: 0, count: 16)
        #expect(Shader.Laws.kernel(Doubling.self, over: .init(columns: 2, rows: 1), buffers: [from, to]))
    }

    @Test func `a stage gives the same answer for the same input`() {
        let stage = Corners(unsafe .init([]))
        #expect(Shader.Laws.vertex(stage, at: 2, instance: 1))
        #expect(Shader.Laws.fragment(stage, at: SIMD2(0.5, 0.25)))
    }
}
