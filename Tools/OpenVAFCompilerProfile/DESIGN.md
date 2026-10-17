# OpenVAF Full Residual Compiler Profile

## Purpose and Scope

This tool is a child of [swift-openvaf](../../DESIGN.md), with no children. It owns
an exact-source patch and reproducible external compiler preparation profile for
OpenVAF-Reloaded commit `fdf2522b70f42793f64b1c72f0195c96dea0cc19`.

## Responsibilities and Boundaries

The opt-in `--full-residuals` compiler flag preserves ordinary deterministic
residual and charge expressions for every generated coordinate before automatic
differentiation. It changes no model source, equations, OSDI 0.4 ABI, native
consumer, solver or standard compiler default. This directory retains the patch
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
Changing the pinned source or patch invalidates compiler/artifact and dependent
numerical receipts; it does not authorize silent model changes or relaxed checks.
