#if Cardinal && canImport(Metal)
    public import Shader

    extension Shader.Metal.Kernel {
        public enum Barrier: Sendable, Hashable {
            case none
            case after
        }
    }
#endif
