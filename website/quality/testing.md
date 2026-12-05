# Testing strategy

MojoTUI treats correctness as a collection of independent contracts. The complete repository check is the release-oriented entry point; focused tasks are useful while developing a particular subsystem.

## Run the complete check

From the repository root:

```sh
pixi install --locked
pixi run --locked check
```

The aggregate task runs the Mojo tests and executable fixtures, PTY and file-service probes, formatting and static checks, release-contract tests, and source-archive handoff tests. The separate [source-artifact workflow](https://github.com/zharia/mojotui/actions/workflows/artifact-smoke.yml) restores the canonical archive and compiles a consumer from that extracted source on the supported platform matrix. The current task graph is defined in [pixi.toml](https://github.com/zharia/mojotui/blob/main/pixi.toml).

## What the checks cover

| Area | Evidence |
| --- | --- |
| Pure behaviour | Mojo unit tests for geometry, layout, clipping, buffer diffs, parsing, editor operations and widgets |
| Headless rendering | Deterministic frame and cell assertions without a live terminal |
| Type contracts | Compile-fail fixtures for invalid nominal values and forbidden API combinations |
| Terminal lifecycle | PTY tests for raw mode, restoration, resize, input, Ctrl-C and failure paths |
| Formatting | Non-mutating formatting check |
| Compiler diagnostics | Package compilation with warnings treated as errors |
| API reference coverage | Parses top-level package re-exports and verifies every exported symbol appears in its package reference and API map |
| Ontology conformance | Enforces an acyclic package dependency graph, pure rendering layers, structural ownership boundaries and the POSIX-only unsafe boundary |
| Type policy | Static scan for prohibited declarations and dynamic escape-hatch types |
| Unsafe boundary | Audit that pointer and FFI operations remain inside the approved platform module |
| Source distribution | Archive handoff tests in the aggregate check; extracted-source consumer smoke in the separate artifact workflow |

## Focused development checks

The repository exposes individual Pixi tasks for narrower feedback:

```sh
pixi run test
pixi run format-check
pixi run type-check
pixi run unsafe-check
pixi run readme-check
pixi run api-reference-check
pixi run ontology-check
pixi run source-artifact-check
```

For terminal behaviour, the PTY and native pipe probes are part of the broader test scripts. Use the repository's scripts and CI definitions rather than copying a subset of those probes into an ad hoc local command.

## Interpreting CI

A configured workflow or platform matrix is not proof that a particular revision passed. Check the exact commit's [CI run](https://github.com/zharia/mojotui/actions/workflows/ci.yml) and retain its result with release evidence.

The detailed phase gates and historical verification record are maintained in [PLAN.md](https://github.com/zharia/mojotui/blob/main/PLAN.md) and [FEASIBILITY.md](https://github.com/zharia/mojotui/blob/main/FEASIBILITY.md).
