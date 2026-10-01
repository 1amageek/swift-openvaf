# Verilog-A and OpenVAF Support

## Purpose and Scope

Parent: [LSI](../DESIGN.md). This Swift package exposes a Verilog-A frontend and
an explicit optional external OpenVAF/OSDI compilation workflow. It does not
establish CoreSpice native device-model execution or numerical qualification.

## Responsibilities and Boundaries

The package owns frontend/compilation contracts and retained compilation
diagnostics. Numerical device evaluation belongs to CoreSpice; process trust
belongs to ToolQualification. External compilation is an identified dependency,
not a substitute for standalone native simulation.

## Related Designs

| Design | Relationship | Contract used | Caution |
|---|---|---|---|
| [LSI](../DESIGN.md) | parent | Model-source and implementation identity | Parsed source is not executable model proof |
| [CoreSpice](../CoreSpice/DESIGN.md) | coordinates with | Device execution boundary | Model derivatives/analyses need native evidence |
| [SignoffToolSupport](../SignoffToolSupport/DESIGN.md) | depends on | Bounded process execution | Timeout/cancellation must clean up processes |
| [ToolQualification](../ToolQualification/DESIGN.md) | coordinates with | Raw qualification observations | Compilation success cannot qualify a model |

## Architecture

```text
Exact Verilog-A source -> frontend -> compilation request/diagnostics
    -> explicit external OpenVAF workflow when selected -> retained OSDI artifact
```

## Contracts and Invariants

Source, include dependencies, selected implementation and generated artifact
identity must agree. Unsupported semantics or unavailable compilation capability
must remain explicit failures. A compiled artifact does not prove native device
evaluation, derivative correctness or corner/analysis coverage.

## Failure, Concurrency, and Constraints

External process lifetime, timeout and cancellation remain bounded at the process
boundary. Compiler diagnostics retain the source context needed for reproduction.
Process/device algorithm resource limits need implementation-specific measurement.

## Verification and Change Impact

Frontend and compilation checks belong to this package; native operating-region,
derivative and DC/AC/transient checks belong to CoreSpice. A changed model source
or compiler invalidates dependent compilation/numerical evidence. External
compiler tests do not close the native simulation item in the system task graph.
