import Shader
import Standard_Library_Extensions_Test_Support
import Testing

@Suite
struct `Shader.Local Tests` {
    func keeps<Element: Shader.Word & Equatable>(_ value: Element, from zero: Element) -> Bool {
        var local = Shader.Local<3, Element>(0)
        guard local[0] == zero, local[1] == zero, local[2] == zero else { return false }
        local[1] = value
        return local[0] == zero && local[1] == value && local[2] == zero
    }

    @Test
    func `local memory starts at zero and keeps each word at its own index`() {
        #expect(keeps(Float(-1.5), from: 0))
        #expect(keeps(Int32.min, from: 0))
        #expect(keeps(UInt32.max, from: 0))
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang)
        func `reading past the last word stops the process`() async {
            await #expect(processExitsWith: .failure) { _ = Shader.Local<3, Int32>(0)[3] }
        }

        @Test(.hang)
        func `writing before the first word stops the process`() async {
            await #expect(processExitsWith: .failure) {
                var local = Shader.Local<3, Int32>(0)
                local[-1] = 1
            }
        }
    #endif
}
