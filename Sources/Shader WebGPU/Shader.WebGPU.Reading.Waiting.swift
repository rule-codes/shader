#if WebGPU && os(WASI)
    import Shader

    extension Shader.WebGPU.Reading {
        struct Waiting {
            var next: Int32 = 0
            var all: [Int32: Shader.WebGPU.Reading] = [:]
        }
    }

    extension Shader.WebGPU.Reading.Waiting {
        mutating func add(_ reading: Shader.WebGPU.Reading) -> Int32 {
            next &+= 1
            all[next] = reading
            return next
        }
    }
#endif
