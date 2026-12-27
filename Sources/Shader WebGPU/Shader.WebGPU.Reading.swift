#if WebGPU
    public import Cardinal
    public import Shader

    #if os(WASI)
        import Synchronization
    #endif

    extension Shader.WebGPU {
        public static func read(at place: UInt32, words count: Cardinal, _ landed: @escaping @Sendable ([UInt32]?) -> Void) {
            #if os(WASI)
                guard let count = Int(exactly: count), count <= Int.max / MemoryLayout<UInt32>.stride else { return landed(nil) }
                let words = UnsafeMutablePointer<UInt32>.allocate(capacity: Swift.max(count, 1))
                let token = Reading.waiting.withLock { $0.add(Reading(address: UInt(bitPattern: words), count: count, landed: landed)) }
                unsafe shaderWebGPURead(Int32(bitPattern: place), Int32(clamping: count), UnsafeMutableRawPointer(words), token)
            #else
                landed(nil)
            #endif
        }
    }

    #if os(WASI)
        extension Shader.WebGPU {
            struct Reading {
                let address: UInt
                let count: Int
                let landed: @Sendable ([UInt32]?) -> Void
            }
        }

        extension Shader.WebGPU.Reading {
            static let waiting = Mutex(Waiting())
        }

        @_expose(wasm, "shader_webgpu_landed")
        @_cdecl("shader_webgpu_landed")
        // swift-linter:disable:next compound identifier
        // REASON: The page calls this function by its export `shader_webgpu_landed`; the Swift name mirrors that C symbol, and no Swift code calls it.
        public func shaderWebGPULanded(_ token: Int32, _ succeeded: Int32) {
            guard let reading = Shader.WebGPU.Reading.waiting.withLock({ $0.all.removeValue(forKey: token) }),
                let words = unsafe UnsafeMutablePointer<UInt32>(bitPattern: reading.address)
            else { return }
            let read = succeeded != 0 ? unsafe Array(UnsafeBufferPointer(start: words, count: reading.count)) : nil
            unsafe words.deallocate()
            reading.landed(read)
        }
    #endif
#endif
