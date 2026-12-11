extension Shader {
    @safe
    public struct Arguments {
        #if SHADER
            @inlinable
            @inline(__always)
            public init() {}
        #else
            @usableFromInline
            internal let addresses: [UnsafeMutableRawPointer]

            @usableFromInline
            internal let textures: [Shader.Texture]

            @unsafe
            @inlinable
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: the host side wraps raw device memory the caller owns; no safe form holds an address the library does not allocate.
            public init(_ addresses: [UnsafeMutableRawPointer], textures: [Shader.Texture] = []) {
                unsafe self.addresses = addresses
                self.textures = textures
            }
        #endif
    }
}

extension Shader.Arguments {
    @inlinable
    @inline(__always)
    public subscript<Element>(number: Int32) -> Shader.Buffer<Element> {
        #if SHADER
            Shader.Buffer(number)
        #else
            unsafe Shader.Buffer(addresses[Int(number)])
        #endif
    }
}

extension Shader.Arguments {
    @inlinable
    @inline(__always)
    public func texture(_ number: Int32) -> Shader.Texture {
        #if SHADER
            Shader.Texture(number)
        #else
            textures[Int(number)]
        #endif
    }
}
