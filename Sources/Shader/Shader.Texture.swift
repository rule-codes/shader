extension Shader {
    @safe
    public struct Texture {
        #if SHADER
            @usableFromInline
            internal let number: Int32

            @inlinable
            @inline(__always)
            public init(_ number: Int32) {
                self.number = number
            }
        #else
            @usableFromInline
            internal let pixels: Shader.Buffer<SIMD4<Float>>

            @usableFromInline
            internal let columns: Int32

            @usableFromInline
            internal let rows: Int32

            @inlinable
            public init?(_ pixels: Shader.Buffer<SIMD4<Float>>, columns: Int32, rows: Int32) {
                guard columns > 0, rows > 0, columns <= Int32.max / SIMD4<Float>.stride / rows else { return nil }
                self.pixels = pixels
                self.columns = columns
                self.rows = rows
            }
        #endif
    }
}

extension Shader.Texture {
    @inlinable
    @inline(__always)
    public func read(at place: Shader.Place) -> SIMD4<Float> {
        #if SHADER
            textureLoad(number, place.column, place.row)
            return SIMD4(texel(0), texel(1), texel(2), texel(3))
        #else
            return pixels[Int32(bitPattern: place.row) &* columns &+ Int32(bitPattern: place.column)]
        #endif
    }

    @inlinable
    @inline(__always)
    public func write(_ vector: SIMD4<Float>, at place: Shader.Place) {
        #if SHADER
            textureStore(number, vector.x, vector.y, vector.z, vector.w, place.column, place.row)
        #else
            pixels[Int32(bitPattern: place.row) &* columns &+ Int32(bitPattern: place.column)] = vector
        #endif
    }

    @inlinable
    @inline(__always)
    public func sample(at point: SIMD2<Float>) -> SIMD4<Float> {
        #if SHADER
            textureSample(number, point.x, point.y)
            return SIMD4(texel(0), texel(1), texel(2), texel(3))
        #else
            let x = Swift.min(Swift.max(point.x - 0.5, 0), Float(columns - 1))
            let y = Swift.min(Swift.max(point.y - 0.5, 0), Float(rows - 1))
            let left = Swift.min(Int32(exactly: x.rounded(.down)) ?? 0, columns - 1)
            let top = Swift.min(Int32(exactly: y.rounded(.down)) ?? 0, rows - 1)
            let right = Swift.min(left + 1, columns - 1)
            let bottom = Swift.min(top + 1, rows - 1)
            let across = x - Float(left)
            let down = y - Float(top)
            let upper = pixels[top &* columns &+ left] * (1 - across) + pixels[top &* columns &+ right] * across
            let lower = pixels[bottom &* columns &+ left] * (1 - across) + pixels[bottom &* columns &+ right] * across
            return upper * (1 - down) + lower * down
        #endif
    }
}
