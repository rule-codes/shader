extension Shader {
    @safe
    public struct Words {
        #if SHADER
            @usableFromInline
            internal let base: Int32

            @inlinable
            @inline(__always)
            internal init(base: Int32) {
                self.base = base
            }
        #else
            @usableFromInline
            internal let base: UnsafeMutableRawPointer

            @unsafe
            @inlinable
            internal init(base: UnsafeMutableRawPointer) {
                unsafe self.base = unsafe base
            }
        #endif
    }
}

extension Shader.Words {
    @inlinable
    @inline(__always)
    public subscript(offset: Int32) -> UInt32 {
        get {
            unsafe load(base, offset)
        }
        nonmutating set {
            unsafe store(base, offset, newValue)
        }
    }
}

extension Shader.Words {
    @inlinable
    @inline(__always)
    public subscript(byte offset: Int32) -> UInt8 {
        get {
            UInt8(truncatingIfNeeded: unsafe loadByte(base, offset))
        }
        nonmutating set {
            unsafe storeByte(base, offset, UInt32(newValue))
        }
    }
}

extension Shader.Words {
    @inlinable
    @inline(__always)
    public subscript(wide offset: Int32) -> UInt64 {
        get {
            unsafe loadWide(base, offset)
        }
        nonmutating set {
            unsafe storeWide(base, offset, newValue)
        }
    }
}
