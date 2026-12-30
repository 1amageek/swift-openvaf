# OpenVAF Full Residual Compiler Profile

## Purpose and Scope

This tool is a child of [swift-openvaf](../../DESIGN.md), with no children. It owns
an exact-source patch and reproducible external compiler preparation profile for
OpenVAF-Reloaded commit `fdf2522b70f42793f64b1c72f0195c96dea0cc19`.

## Responsibilities and Boundaries

The opt-in `--full-residuals` compiler flag preserves ordinary deterministic
residual and charge expressions for every generated coordinate before automatic
differentiation. It changes no model source, equations, OSDI 0.4 ABI, native
consumer, solver or default selection of the flags. One upstream metadata defect is
corrected for every compilation, as the contracts below state. This directory retains the patch
and source identity, not a vendored compiler or a Swift package dependency.

## Related Designs

| Design | Relationship | Contract Used | Summary | Cautions |
|---|---|---|---|---|
| [swift-openvaf](../../DESIGN.md) | parent | Explicit identified external compiler | Preparation workflow | Arguments are already caller-selected |
| [OSDI evaluation verification](../../../swift-osdi/Tools/OSDIEvaluationVerification/DESIGN.md) | used by | Exact compiler and artifact identity | Independent F/Q/G/C qualification | Compilation alone is not derivative proof |

## Architecture

```text
pinned source + exact tracked patch + selected LLVM/Rust
  -> patched external compiler
    -> default: existing small-signal specialization
    -> --full-residuals: preserve ordinary residual expressions
      -> existing DAE automatic differentiation -> unchanged OSDI 0.4 artifact
        -> independent direct-ABI and finite-difference verification
```

## Contracts and Invariants

The new flag defaults to false. Its value travels explicitly from CLI parsing
through compiler options and OSDI compilation to topology construction. When true,
topology skips only `prune_small_signal`, before DAE differentiation; all other
lowering and optimization steps remain selected as before. Existing library
callers select false. The usual ABI header and exports remain unchanged. Enabled-profile batch cache
files use a distinct `.full-residuals.osdi` suffix; default cache names remain
unchanged, preventing reuse of a specialized artifact for a full-residual request.

Pinned `sim_back/src/dae.rs` identifies small-signal parameters as always zero in
large-signal simulation. `topology/small_signal_network.rs` moves eligible grounded
internal linear contributions into a separate dimension. `dae/builder.rs` retains
that dimension in Jacobians while ordinary residual storage omits it. Consequently
the old compiler can export zero F with unit G at a nonzero auxiliary coordinate.
The profile prevents that transformation instead of reconstructing F from G.

The patch also corrects one upstream defect for every compilation, with or without the
flags. `osdi/src/ndatable.rs` wrote `num_attr` of each nature one too large, so a nature
showed the first attribute of the next entry, and the last range could pass the end of the
table. OSDI 0.4 defines `num_attr` as the number of attributes of that nature. Upstream
has the same correction since `d1d2caeb31b512c600d43b09ffefe86afa3d1c73`, together with
OSDI 0.5, which this profile does not take over. The correction changes metadata only.

The program header is pinned to the version with input kinds 13 to 15. This compiler emits
kinds up to 12, whose meaning did not change, so its semantic profile stays the same.

## Runtime Flows

Preparation verifies source revision and patch applicability before applying it.
The caller explicitly supplies checkout/build locations, process budgets, build
parallelism and LLVM selection. Build and model compilation receipts bind source,
patch, compiler executable, arguments and artifact digests. Evaluation does not
launch this compiler.

## Failure, Concurrency, and Constraints

Wrong revision, a dirty conflicting checkout, failed patch application, missing
build prerequisites, process timeout and failed compilation remain explicit
failures. LLVM is a caller-provided local dependency; no system installation is
implicit. Build resources are coordinated separately from Swift package builds.

## Verification and Change Impact

A focused upstream Rust topology regression uses a grounded unit resistive
self-stamp, matching the compiler candidate rule, and bias-dependent charge and
external resistive coupling. It distinguishes the default specialized
residual from the enabled full expression, and CLI parsing checks default/flag
selection. Actual compiled auxiliary RC behavior verifies nonzero residuals and
bias-dependent derivatives; unchanged-source BSIM-BULK is compared through the
independent OSDI observer and all active-coordinate finite differences. The default
profile is also executed to demonstrate that its existing specialization remains.
The nature regression compiles natures with known attributes and a discipline without any,
and requires ranges that hold exactly their own entries and end with the table.
Changing the pinned source or patch invalidates compiler/artifact and dependent
numerical receipts; it does not authorize silent model changes or relaxed checks.

## Source-Faithful Precision Extension

The opt-in precision profile emits the independent versioned program defined by
[CompilerPrecision](../../../swift-osdi/Sources/COSDI/CompilerPrecision/DESIGN.md).
That child design owns the program/setup schema, root axes and numerical boundary.
This profile owns the precise compiler tap, unoptimized model/instance defaults,
original DAE automatic differentiation, optional image export and reproducible
source/compiler/artifact identities. Ordinary OSDI compilation remains unchanged.

The precision lowering expands limexp's compound cutoff and vt's compound ratio
into explicit MIR arithmetic. It bypasses f64 arithmetic optimization and native
initialization cache splitting. Setup roots are resolved given/default phi values,
not the native setup's conditional default-store values. Existing CFG-only
simplification remains permitted. Model setup resolves instance defaults; instance
setup applies explicit instance override, then model-supplied value, then the
original default expression in the instance context.

Focused compiler tests must distinguish compound f64 folding from retained
instructions, preserve nonzero nonlinear low-coordinate residuals, validate
parameter/default/given precedence and inspect actual exported program roots.
All four unchanged official models require exact program opcode inventories and
precision-aware independent qualification before success is claimed. Cold Rust
builds are separately admitted with bounded time, jobs and free-storage monitoring.

When `--precision-v1` is selected, the ordinary OSDI side of that newly identified
image also constructs its DAE from the same pre-fold topology. Native f64
optimization and cache lowering happen only after the unknown-coordinate axes
are fixed. Both precision lanes apply the existing upstream operating-point
value/control taint classifier before arithmetic optimization: only preparation-only
collapse hints and implicit-collapse metadata survive. Dynamic voltage/time/analysis
guards cannot become static collapse through later f64 simplification. Emitted
roots include native auxiliary-current collapse implications. Extra auxiliary coordinates remain visible and are qualified with the
new artifact; they are never inferred zero to match a legacy image. Flag-off
compilation keeps its existing constructor and topology behavior.

[inspect_precision.py](inspect_precision.py) extracts bounded program bytes from
an exact SHA-256-identified trusted image, validates the envelope and retains
program hashes, table geometry and actual opcode inventory. This is structural
artifact evidence; numeric evaluation and independent residual replay own
behavioral qualification.
