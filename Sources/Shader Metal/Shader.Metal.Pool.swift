#if Cardinal && canImport(Metal)
    public import Shader
    public import Metal
    public import Cardinal

    extension Shader.Metal {
        public struct Pool {
            let bound: Int
            var buffers: [Int: [(buffer: any MTLBuffer, given: UInt64)]] = [:]
            var bytes = 0
            var given: UInt64 = 0

            public init(bound: Cardinal = 2_147_483_648) {
                self.bound = Int(clamping: bound)
            }
        }
    }

    extension Shader.Metal.Pool {
        public static func size(_ length: Cardinal) -> Cardinal {
            let length = Swift.max(UInt(length), 256)
            guard length > 1 << 20 else { return Cardinal((1 as UInt) << (UInt.bitWidth - (length - 1).leadingZeroBitCount)) }
            let last = (length - 1) | (1 << 20 - 1)
            return Cardinal(last == .max ? last : last + 1)
        }

        public static func fitting(_ size: Cardinal, among sizes: some Swift.Sequence<Cardinal>) -> Cardinal? {
            var best: Cardinal?
            for other in sizes where other >= size && UInt(other) - UInt(size) <= UInt(size) && other < best ?? .max { best = other }
            return best
        }

        public mutating func take(_ size: Cardinal) -> Sheet? {
            let asked = Int(bitPattern: size)
            guard let size = buffers[asked] == nil ? Self.fitting(size, among: buffers.keys.lazy.map { Cardinal(UInt($0)) }).map({ Int(bitPattern: $0) }) : asked,
                let held = buffers[size]?.popLast()
            else { return nil }
            if buffers[size]?.isEmpty == true { buffers[size] = nil }
            bytes -= size
            return Sheet(buffer: held.buffer)
        }

        public mutating func give(_ sheet: consuming Sheet) {
            let buffer = sheet.buffer
            let length = buffer.length
            guard length <= bound else { return }
            given += 1
            buffers[length, default: []].append((buffer, given))
            bytes += length
            while bytes > bound, let oldest = buffers.min(by: { ($0.value.first?.given ?? .max) < ($1.value.first?.given ?? .max) })?.key {
                buffers[oldest]?.removeFirst()
                if buffers[oldest]?.isEmpty == true { buffers[oldest] = nil }
                bytes -= oldest
            }
        }
    }
#endif
