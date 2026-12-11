extension Shader {
    public enum Lane {}
}

extension Shader.Lane {
    @inlinable
    @inline(__always)
    public static var index: Int32 {
        #if SHADER
            lane()
        #else
            0
        #endif
    }

    @inlinable
    @inline(__always)
    public static var count: Int32 {
        #if SHADER
            lanes()
        #else
            1
        #endif
    }

    @inlinable
    @inline(__always)
    public static func wait() {
        #if SHADER
            barrier()
        #endif
    }

    @inlinable
    @inline(__always)
    public static func sum(_ number: Float) -> Float {
        #if SHADER
            prefix(number)
        #else
            number
        #endif
    }

    @inlinable
    @inline(__always)
    public static func last(_ number: Float) -> Float {
        #if SHADER
            final(number)
        #else
            number
        #endif
    }
}
