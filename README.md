# swift-openvaf

swift-openvaf provides a Verilog-A frontend and an isolated workflow for compiling
models with an external OpenVAF executable.

## Responsibility

| swift-openvaf owns | swift-openvaf does not own |
|---|---|
| Verilog-A source parsing and compiler-facing contracts | Circuit simulation or model execution |
| OpenVAF executable discovery and bounded process invocation | Workspace flow orchestration |
| Compilation workspaces, output artifacts, provenance, and typed failures | Tool qualification or PDK policy |
| A qualification CLI for the compiler boundary | DesignDatabase persistence or release authorization |

## Public products and traits

| Surface | Role |
|---|---|
| `OpenVAFSupport` | External OpenVAF workflow |
| `VerilogACompiler` | Verilog-A frontend |
| `openvaf-qualification` | Compiler-boundary qualification CLI |
| `OpenVAFCLI`, `VerilogACompiler` traits | Build-time feature selection |

## Start here

```bash
swift build
```

## Documentation

- [Detailed compiler and configuration reference](docs/reference.md)
- [Current work](REMAINING_TASKS.md)
- [Changelog](CHANGELOG.md)
