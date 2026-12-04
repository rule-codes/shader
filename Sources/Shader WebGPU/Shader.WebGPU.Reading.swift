#if WebGPU
    public import Cardinal
    public import Shader

    extension Shader.WebGPU {
        /// Reads words of the heap once the GPU has run every command sent before, without waiting for it: a page
        /// cannot wait for the GPU within a turn, so `landed` is called on a later turn, with the words, or with nil
        /// where they could not be read. Elsewhere than in WebAssembly it is called at once with nil.
        public static func read(at place: UInt32, words count: Cardinal, _ landed: @escaping @Sendable ([UInt32]?) -> Void) {
            #if os(WASI)
                let count = Int(bitPattern: count)
                let words = UnsafeMutablePointer<UInt32>.allocate(capacity: Swift.max(count, 1))
                let token = unsafe Reading.waiting.add(Reading(address: UInt(bitPattern: words), count: count, landed: landed))
                unsafe shaderWebGPURead(Int32(bitPattern: place), Int32(clamping: count), UnsafeMutableRawPointer(words), token)
            #else
                landed(nil)
            #endif
        }

        @available(*, deprecated, message: "rewrite: read(at: $0, words: Cardinal(UInt(clamping: $1)), $2)")
        @_disfavoredOverload
        public static func read<Count: BinaryInteger>(at place: UInt32, words count: Count, _ landed: @escaping @Sendable ([UInt32]?) -> Void) {
            read(at: place, words: Cardinal(UInt(clamping: count)), landed)
        }
    }

    extension Shader.WebGPU {
        /// A read of the heap the page has not answered yet: the address of the words the page writes, and who is told.
        struct Reading {
            let address: UInt
            let count: Int
            let landed: @Sendable ([UInt32]?) -> Void
        }
    }

    extension Shader.WebGPU.Reading {
        // SAFETY: The reads not yet answered. A module in a page runs on one thread, and only the page's answers take a reading out.
        nonisolated(unsafe) static var waiting = Waiting()
    }

    #if os(WASI)
        /// The page's answer to a read: its words are in place, or, `succeeded` zero, they could not be read.
        @_expose(wasm, "shader_webgpu_landed")
        @_cdecl("shader_webgpu_landed")
        // swift-linter:disable:next compound identifier
        // REASON: The page calls this function by its export `shader_webgpu_landed`; the Swift name mirrors that C symbol, and no Swift code calls it.
        public func shaderWebGPULanded(_ token: Int32, _ succeeded: Int32) {
            guard let reading = unsafe Shader.WebGPU.Reading.waiting.all.removeValue(forKey: token),
                let words = unsafe UnsafeMutablePointer<UInt32>(bitPattern: reading.address)
            else { return }
            let read = succeeded != 0 ? unsafe Array(UnsafeBufferPointer(start: words, count: reading.count)) : nil
            unsafe words.deallocate()
            reading.landed(read)
        }
    #endif
#endif
