import Shader
import Standard_Library_Extensions_Test_Support
import Testing

@Suite
struct `Shader.Arguments Tests` {
    @Test
    func `A kernel is given each buffer by its number`() {
        var words: [UInt32] = [1, 2]
        words.withUnsafeMutableBytes { words in
            let arguments = unsafe Shader.Arguments([words.baseAddress!, words.baseAddress! + 4])
            #expect((arguments[0] as Shader.Buffer<UInt32>)[0] == 1)
            #expect((arguments[1] as Shader.Buffer<UInt32>)[0] == 2)
        }
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang)
        func `A buffer past the last one given stops the process`() async {
            await #expect(processExitsWith: .failure) {
                let word = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 4)
                _ = unsafe Shader.Arguments([word])[1] as Shader.Buffer<UInt32>
            }
        }

        @Test(.hang)
        func `A texture past the last one given stops the process`() async {
            await #expect(processExitsWith: .failure) {
                _ = unsafe Shader.Arguments([]).texture(0)
            }
        }
    #endif
}
