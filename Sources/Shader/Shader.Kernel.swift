extension Shader {
    public protocol Kernel {
        init(_ arguments: Shader.Arguments)

        func run(at place: Shader.Place)
    }
}

extension Shader.Kernel {
    @inlinable
    public func run(over grid: Shader.Grid) {
        var row: UInt32 = 0
        while row < grid.rows {
            var column: UInt32 = 0
            while column < grid.columns {
                run(at: Shader.Place(column: column, row: row))
                column += 1
            }
            row += 1
        }
    }
}
