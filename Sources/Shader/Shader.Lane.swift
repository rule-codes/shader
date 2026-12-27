extension Shader {
    public enum Lane {}
}

extension Shader.Lane {
    @inlinable
    @inline(__always)
    public static var index: Int32 {
        lane()
    }

    @inlinable
    @inline(__always)
    public static var count: Int32 {
        lanes()
    }

    @inlinable
    @inline(__always)
    public static func wait() {
        barrier()
    }

    @inlinable
    @inline(__always)
    public static func sum(_ number: Float) -> Float {
        prefix(number)
    }

    @inlinable
    @inline(__always)
    public static func last(_ number: Float) -> Float {
        final(number)
    }
}
