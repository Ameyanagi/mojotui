# Roadmap

The roadmap is gated: each phase must meet its exit criteria before later layers rely on it. This page is an orientation, not a second source of truth.

## Current baseline

The current fork baseline remains pinned to exact stable Mojo **1.0.0**. The rendering, terminal, widget, application-host, editor, form and runtime-neutral adapter layers have substantial implementations and test coverage. The project remains experimental and pre-1.0; implementation coverage does not imply every public surface has the same stability tier.

The current status and evidence are recorded in the root [PLAN.md](https://github.com/zharia/mojotui/blob/main/PLAN.md), [API stability policy](https://github.com/zharia/mojotui/blob/main/docs/stability.md) and [compatibility statement](https://github.com/zharia/mojotui/blob/main/docs/compatibility.md).

## Active workstreams

### Mojo 1.2.0 compiler modernization

Upgrade the exact compiler pin, repair source and API changes, align dependency and package metadata, regenerate the lockfile, and run the full source, PTY and installed-consumer verification matrix. The workstream is planned; no 1.2.0 compatibility is claimed.

### Public API and package-boundary modernization

Continue tightening public contracts, import boundaries, extension support and API stability. Breaking changes remain possible before 1.0 and must be accompanied by migration guidance.

### Ecosystem depth

Improve editor integration, form controls, inline output, runtime adapters and advanced widgets only where real application needs justify them. A concrete integration with private Mojo runtime internals remains out of scope.

### Release engineering

Maintain exact compiler-specific package metadata, source archives, consumer smoke tests and platform CI evidence. A release is not complete merely because source code compiles on one machine.

## Roadmap authority

The detailed plan defines phase status, dependencies, risks and exit criteria. Consult [PLAN.md](https://github.com/zharia/mojotui/blob/main/PLAN.md) rather than inferring completion from this overview.
