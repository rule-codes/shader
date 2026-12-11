#if Cardinal && canImport(Metal)
    public import Shader
    public import Metal

    extension Shader.Metal.Pool {
        public struct Sheet: ~Copyable {
            public let buffer: any MTLBuffer

            public init(buffer: any MTLBuffer) {
                self.buffer = buffer
            }
        }
    }
#endif
