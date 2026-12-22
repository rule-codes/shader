import Shader
import Testing

@Suite
struct `Shader.Lane Tests` {
    @Test
    func `off the GPU a group is one lane, whose sum and last are its own number`() {
        #expect(Shader.Lane.count == 1)
        #expect(Shader.Lane.index == 0)
        let sum = Shader.Lane.sum(2.5)
        Shader.Lane.wait()
        #expect(sum == 2.5)
        #expect(Shader.Lane.last(sum) == 2.5)
    }
}
