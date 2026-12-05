# Contributing to MojoTUI

Thanks for helping build MojoTUI. Contributions should preserve its core
properties: deterministic rendering, explicit terminal capabilities, Unicode
correctness, and testable behavior without a live terminal.

## Development environment

Clone the repository. You can install Pixi directly, or use the optional Nix
flake to provide the system development tools:

```bash
nix develop
```

Then install the locked Pixi environment and run:

```bash
pixi install --locked
pixi run check
```

`pixi run check` is the required local gate. It covers formatting, strict type
and safety checks, the Mojo test suites, compile-fail fixtures, and PTY-backed
terminal tests. The Nix shell is documented in [docs/nix.md](docs/nix.md);
Pixi remains the source of truth for Mojo and project dependencies. See
`PLAN.md`, `ARCHITECTURE.md`, `RUNTIME.md`, and `TYPE_SAFETY.md` before
changing the corresponding subsystem.

## Changes

- Keep public imports deliberate; do not expose implementation details from
  `mojotui/__init__.mojo` or subpackage roots accidentally.
- Add focused unit tests for behavior changes and regression tests for fixes.
- Add virtual-buffer assertions for rendering changes. Add PTY coverage when
  behavior depends on a real terminal session.
- Keep platform-specific and unsafe operations inside the established terminal
  boundary.
- Treat `docs/ontology.md` as normative. Update `architecture/ontology.json` and
  add or adjust conformance tests whenever a package dependency, ownership rule,
  or architectural invariant changes. Run `pixi run ontology-check`.
- Update user documentation and `CHANGELOG.md` when a change affects users.
- Include reproducible benchmark methodology with performance changes.

## Branch and release discipline

All implementation work takes place on the long-lived `development` branch or
short-lived topic branches created from it. Do not develop directly on
`main`.

- Push ordinary development commits to `development` (or a topic branch).
- Open topic-branch pull requests against `development`.
- Keep `main` reserved for deliberate milestone promotions from
  `development`; do not routinely sync every development commit to it.
- Promote only coherent, reviewed milestone achievements after the full
  required CI matrix is green. A milestone promotion should be an explicit
  pull request from `development` to `main`, with release notes and migration
  guidance where applicable.
- Automation that changes project state must target `development` and must
  not bypass its review and validation gates.

## Pull requests

Keep pull requests scoped and explain the public behavior, tests, compatibility
impact, and performance impact. Run `pixi run check` before requesting review.
Breaking public API changes must be identified explicitly.

By contributing, you agree that your contribution is licensed under either the
Apache License 2.0 or the MIT License, at the user's option.
