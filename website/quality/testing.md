# Testing strategy

MojoTUI treats correctness as a collection of independent, testable contracts.

## Pure unit and property tests

Geometry, layout, clipping, buffer diffs, parsing, cursor motion, selections and undo invariants are tested independently of terminal presentation.

## Headless snapshots

The headless backend allows tests to inspect rendered cells and deterministic output without a live terminal. Theme tests should pass explicit terminal capabilities.

## Compile-time contract tests

Compile-fail fixtures verify nominal type boundaries and ensure invalid API combinations are rejected by the compiler.

## PTY lifecycle tests

Pseudo-terminal integration tests exercise raw mode, restoration, resize, fragmented input, Ctrl-C and failure paths.

## Static quality gates

The project check includes formatting, warnings-as-errors compilation, strict type policy, README example checks and an unsafe/FFI boundary audit.

```sh
pixi run --locked check
```

The command and current evidence are documented in [PLAN.md](https://github.com/zharia/mojotui/blob/main/PLAN.md). This site does not claim that a check has run locally merely because the command is available.
