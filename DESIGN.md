# Verilog-A and OpenVAF Support

## Purpose and Scope

Parent: [LSI](../../DESIGN.md). This Swift package exposes a Verilog-A frontend and
an explicit optional external OpenVAF/OSDI compilation workflow. It does not
establish CoreSpice native device-model execution or numerical qualification.
Child: [Full-residual compiler profile](Tools/OpenVAFCompilerProfile/DESIGN.md).

## Responsibilities and Boundaries

The package owns frontend/compilation contracts and retained compilation
diagnostics. The independent [OSDI connection](../swift-osdi/DESIGN.md) consumes
compiled native models; CoreSpice owns circuit equations and analyses. Process
trust belongs to ToolQualification. External compilation is an identified local
preparation step; ordinary simulation consumes an existing artifact without starting
a compiler.

## Related Designs

| Design | Relationship | Contract used | Caution |
|---|---|---|---|
| [LSI](../../DESIGN.md) | parent | Model-source and implementation identity | Parsed source is not executable model proof |
| [CoreSpice](../../Products/CoreSpice/DESIGN.md) | coordinates with | Circuit equations and analyses | OSDI connection does not qualify circuit solving |
| [swift-osdi](../swift-osdi/DESIGN.md) | used by | Exact compiled artifact identity | Consumer does not depend on compiler workflow |
| [SignoffToolSupport](../SignoffToolSupport/DESIGN.md) | depends on | Bounded process execution | Timeout/cancellation must clean up processes |
| [CircuiteFoundation FileSystem](../CircuiteFoundation/Sources/CircuiteFoundationFileSystem/DESIGN.md) | depends on | ArtifactReferencing and local content references | Output/log binding requires the qualified macOS or Linux host implementation; portable Core carries identity only |
| [ToolQualification](../ToolQualification/DESIGN.md) | coordinates with | Raw qualification observations | Compilation success cannot qualify a model |
| [Compiler profile](Tools/OpenVAFCompilerProfile/DESIGN.md) | child | Pinned source, opt-in full residual generation and reproducible patch | Default generation differs from upstream only in the corrected nature attribute counts; the OSDI ABI remains unchanged |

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
Source-faithful point evaluation of auxiliary small-signal coordinates uses the
explicit full-residual compiler profile. Its opt-in generation setting is passed
through the existing compiler-argument contract and bound to the output artifact;
the profile does not change the consumer ABI or run a compiler during simulation.

## Failure, Concurrency, and Constraints

External process lifetime, timeout and cancellation remain bounded at the process
boundary. Compiler diagnostics retain the source context needed for reproduction.
Process/device algorithm resource limits need implementation-specific measurement.

## Verification and Change Impact

Frontend and compilation checks belong to this package. Native point-evaluation
and derivative transport checks belong to swift-osdi; circuit operating-point and
DC/AC/transient checks belong to CoreSpice. A changed model source
or compiler invalidates dependent compilation/numerical evidence. External
compiler tests do not close the native simulation item in the system task graph.

## Runtime Flows

```text
Caller budgets -> staged source/include snapshot -> executable/version observation
    -> bounded process invocation -> unchanged executable/input checks
    -> exact output/log references + compiler digest + host/selected-target evidence
Failure -> Codable compilation report + in-memory owned process failure
```

## State, Ownership, and Lifecycle

The installation cache uses the same Mutex-protected state and Sendable contract
on all compiled hosts. Hashing and process I/O stay outside its critical section.
Compilation refuses missing version metadata or observed executable replacement;
unknown/nil version is not successful compilation evidence. The executable digest
identifies the invoked file (including a caller-supplied wrapper), not an unobserved
compiler hidden behind a wrapper. Before/after observations are not an atomic
filesystem execution lease. Inputs are privately staged and rechecked after the
invocation before successful artifact evidence is published.

## Stage III Process and Evidence Contract

- OpenVAFConfiguration requires caller-selected maximumOutputByteCount and
  cleanupTimeout. There is no universal retention/cleanup budget. CLI values come
  from explicit environment configuration; tests select known payload limits.
- The process adapter calls TimedProcessRunning with concrete in-memory control.
  Caller Task cancellation remains valid. No arbitrary cancellation callback or
  detached monitoring task is introduced.
- Actual process failures preserve the complete TimedProcessFailure (primary
  cause, retained raw bytes, secondary issue, pending cleanup handle). Public error
  cases carry this in-memory owner separately from the Codable compilation report.
  Availability failures also retain pending cleanup ownership. The caller must
  finish or explicitly transfer a pending handle before discarding the error.
- Stdout/stderr artifacts preserve bytes, including invalid UTF-8. Text decoding is
  limited to diagnostics and version parsing.
- Compilation success requires recognized version metadata, unchanged observed
  executable and staged inputs, and a regular independent nonempty output file.
  The producer build records the observed executable SHA-256. Selected target
  arguments and actual host platform/architecture are retained; an external shim
  does not prove its hidden container target. OSDI numerical evaluation and tool
  trust qualification remain separate responsibilities.
- The declared native frontend/macOS adapter and Ubuntu 24.04 OpenVAF profile stay
  supported. Native tests do not establish Linux execution. Actual pinned noble
  image OS/compiler identity, real OpenVAF 23.5.0 compilation, malformed input,
  timeout, CLI and protocol consumer executions are required local evidence.

The public success boundary records observed executable bytes, not an immutable
executed-binary lease. Actual ELF/image identities and selected target arguments
are separately retained in real-tool evidence. The qualification CLI requires
OPENVAF_MAXIMUM_OUTPUT_BYTES, OPENVAF_CLEANUP_TIMEOUT_SECONDS and OPENVAF_TARGET;
operators select the budgets, and the target is passed explicitly to OpenVAF.

| State | macOS / Linux storage | Read / mutation | Release |
|---|---|---|---|
| Installation cache | identical Mutex dictionary | snapshot hashes outside lock; cache lookup/store inside lock | compiler-owned cache |
| Process cancellation/cleanup | SignoffToolSupport public owners | concrete control / joined runner | bounded result or transferred cleanup handle |

The host-only process adapter has no WASM/Embedded process profile. This change
introduces no target-dependent shared-state or Sendable weakening.

Failure report construction also rechecks staged input digests. If a failed
process mutated an input, raw process failure and cleanup ownership survive with
report nil and an explicit evidenceFailure; the package never binds current bytes
to a pre-invocation digest. Version-query refusals retain their observed reason.

A pending process cleanup handle also defers filesystem report bindings: the raw
failure owner is returned with report nil and an explicit reason, rather than
reading files while an owned process may still mutate them.
