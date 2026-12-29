# shader

Use this package to write a kernel, code that runs at every place of a grid over buffers, once in Swift.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/shader", branch: "main")`
- `.product(name: "Shader", package: "shader")`
- `.product(name: "Shader Metal", package: "shader")`
- `.product(name: "Shader WebGPU", package: "shader")`, which needs `traits: ["WebGPU"]` on the `.package` line

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Shader` (library)
- `Shader Metal` (library)
- `Shader WebGPU` (library)

## Traits

- `Cardinal`
- `WebGPU`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Shader

- `Shader` (enum)
- `Shader.Arguments` (struct)
- `Shader.Buffer` (struct)
- `Shader.Component` (protocol)
- `Shader.Corner` (struct)
- `Shader.Element` (protocol)
- `Shader.Fragment` (protocol)
- `Shader.Grid` (struct)
- `Shader.Handed` (struct)
- `Shader.Kernel` (protocol)
- `Shader.Lane` (enum)
- `Shader.Local` (struct)
- `Shader.Math` (enum)
- `Shader.Place` (struct)
- `Shader.Surface` (struct)
- `Shader.Texture` (struct)
- `Shader.Vertex` (protocol)
- `Shader.Word` (protocol)
- `Shader.Words` (struct)

### Shader_Metal

- `Shader.Metal` (enum)
- `Shader.Metal.Timing` (class)
- `Shader.Metal.Timing.Entry` (struct)

### Shader_WebGPU

- `Shader.WebGPU` (enum)
- `Shader.WebGPU.Blend` (struct)
- `Shader.WebGPU.Blend.Factor` (enum)
- `Shader.WebGPU.Blend.Operation` (enum)
- `Shader.WebGPU.Blend.Part` (struct)
- `Shader.WebGPU.Heap` (struct)
- `Shader.WebGPU.Kernel` (struct)
- `Shader.WebGPU.Pass` (enum)
- `Shader.WebGPU.Stage` (struct)
- `Shader.WebGPU.Texture` (struct)
- `Shader.WebGPU.Texture.Format` (enum)
