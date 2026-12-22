import Shader
import Testing

@Suite
struct `Shader.Element Tests` {
    func bytes<Element: Shader.Element & Equatable>(of value: Element, at index: Int32) -> [UInt8] {
        var memory = [UInt8](repeating: 0xEE, count: 48)
        memory.withUnsafeMutableBytes { memory in
            let buffer = unsafe Shader.Buffer<Element>(memory.baseAddress!)
            buffer[index] = value
            #expect(buffer[index] == value)
        }
        let start = Int(index * Element.stride)
        let end = start + Int(Element.stride)
        #expect(memory[..<start].allSatisfy { $0 == 0xEE })
        #expect(memory[end...].allSatisfy { $0 == 0xEE })
        return Array(memory[start..<end])
    }

    @Test
    func `a whole number is kept low byte first at its own stride`() {
        #expect(bytes(of: UInt8(0x12), at: 5) == [0x12])
        #expect(bytes(of: UInt32(0x1234_5678), at: 1) == [0x78, 0x56, 0x34, 0x12])
        #expect(bytes(of: Int32(-2), at: 2) == [0xFE, 0xFF, 0xFF, 0xFF])
        #expect(bytes(of: UInt64(0x0102_0304_0506_0708), at: 1) == [8, 7, 6, 5, 4, 3, 2, 1])
    }

    @Test
    func `a vector is kept as its components in order without a gap`() {
        #expect(bytes(of: SIMD2<Int16>(-2, 0x0102), at: 1) == [0xFE, 0xFF, 0x02, 0x01])
        #expect(bytes(of: SIMD4<Int16>(1, 2, 3, -1), at: 1) == [1, 0, 2, 0, 3, 0, 0xFF, 0xFF])
        #expect(bytes(of: SIMD2<Float16>(1, -2), at: 1) == [0x00, 0x3C, 0x00, 0xC0])
        #expect(bytes(of: SIMD4<Float16>(1, -2, 0.5, 0), at: 1) == [0x00, 0x3C, 0x00, 0xC0, 0x00, 0x38, 0x00, 0x00])
        #expect(bytes(of: SIMD2<Float>(1, -2), at: 1) == [0, 0, 0x80, 0x3F, 0, 0, 0, 0xC0])
        #expect(bytes(of: SIMD2<UInt32>(1, 2), at: 1) == [1, 0, 0, 0, 2, 0, 0, 0])
    }
}
