# Mojo 1.2.0 migration

## Objective

Move MojoTUI from exact stable Mojo 1.0.0 to exact stable Mojo 1.2.0 without
weakening its type, warning, determinism, test, package, or platform contracts.
This is a compiler and artifact compatibility migration, not a feature-driven
rewrite.

The migration is developed on `milestone/mojo-1.2.0`, based on
`development`. It must merge back into `development`; promotion to `main`
is a separate milestone decision.

## Baseline and constraints

- Current published MojoTUI package: `0.1.2`.
- Current workspace and recipe compiler: exact Mojo `1.0.0`.
- Current Moji dependency: `mojo-moji==0.1.0`, built with exact Mojo
  `1.0.0`.
- Supported targets: `osx-arm64`, `linux-64`, and `linux-aarch64`.
- The `.mojoc` artifact is compiler-specific. A Mojo 1.0.0 precompiled
  dependency must not be assumed loadable by Mojo 1.2.0.

**External prerequisite — now actively being resolved:** the upstream
`Ameyanagi/moji` source and `mojo-moji 0.1.0` artifact remain pinned to Mojo
1.0.0. A migration is now in progress in the user-owned fork
[`zharia/moji`](https://github.com/zharia/moji), branch
`milestone/mojo-1.2.0`, with draft
[PR #1](https://github.com/zharia/moji/pull/1). That branch pins Mojo 1.2.0,
builds compiler-specific package `0.2.0`, migrates the immutable grapheme
origin model, and validates the Unicode 17 corpus. Linux source tests and
Linux/macOS package builds have passed; the full macOS source test remains
pending. The package has not yet been published to modular-community.
MojoTUI must retain its 1.0.0 baseline until the Moji 0.2.0 recipe is accepted,
published, and independently install-smoked.

## Upstream migration evidence

Review both release notes, because this is a 1.0.0 → 1.2.0 migration and the
1.1.0 removals are cumulative:

- [Mojo 1.1.0 release notes](https://mojolang.org/releases/v1.1.0/)
- [Mojo 1.2.0 release notes](https://mojolang.org/releases/v1.2.0/)

### Mojo 1.1.0 audit

- [ ] Reject implicit variable declarations; walrus assignment must target an
      existing variable.
- [ ] Remove any remaining `read` argument convention; use `imm`.
- [ ] Audit unified-closure changes and remove legacy closure parameter forms.
- [ ] Audit `@parameter` syntax; use `comptime if` / `comptime for` and the
      supported legacy closure decorator only where genuinely required.
- [ ] Audit removed standard-library names and aliases, including
      `UnsafeMaybeUninit`, `InlineArray`, pointer/origin aliases, and removed
      overloads.
- [ ] Audit old pointer spellings and deprecated APIs under the project's
      warnings-as-errors policy.
- [ ] Replace deprecated `as_c_string_slice()` with
      `as_c_string_span()` where used. The current POSIX boundary contains
      calls to the former spelling.
- [ ] Confirm no dependency uses the removed public async task API or
      `.mojopkg` artifacts.

### Mojo 1.2.0 audit

- [ ] Confirm no mutation is attempted through `StringSpan`; removed
      `MutStringSpan` / `MutStringSlice` names must not be used.
- [ ] Replace pointer-and-length byte hashing with `hash_bytes()` and use
      `std.hash` where applicable.
- [ ] Audit empty tuple type positions: use `Tuple[]`; `()` denotes a tuple
      value.
- [ ] Audit asynchronous spellings. Unprefixed `async` / `await` now warn
      that async remains unstable; do not introduce async as a dependency of
      the synchronous runtime-neutral host.
- [ ] Audit FFI character assumptions for target-specific `c_char`
      signedness. Linux ARM64 must be included in the test matrix.
- [ ] Review pattern matching only where it improves clarity; new syntax is
      not a migration requirement.

## Migration sequence and gates

### Gate 0 — dependency readiness

- [ ] Obtain a Moji source release that supports Mojo 1.2.0.
- [ ] Build and publish a new immutable `mojo-moji` package version with exact
      Mojo 1.2.0 build, host, and run requirements.
- [ ] Verify that package exists for all three supported platforms and that
      its installed-package test and clean consumer test pass.
- [ ] Record its exact version and artifact provenance before changing this
      workspace's dependency pin.

### Gate 1 — compiler and source migration

- [ ] Pin exact Mojo 1.2.0 in `pixi.toml`.
- [ ] Regenerate `pixi.lock` using Pixi; never edit the lock manually.
- [ ] Update the Conda recipe to exact Mojo 1.2.0 and the verified Moji package.
- [ ] Update release-contract and package-metadata checks so compiler versions
      are derived from and cross-checked against the workspace/recipe rather
      than hard-coded to 1.0.0.
- [ ] Resolve every compiler diagnostic without suppressing warnings or
      weakening strict typing.
- [ ] Keep raw pointers and FFI confined to the existing audited platform
      boundary. Add tests for any ABI-sensitive correction.

### Gate 2 — source validation

- [ ] Run the complete locked `pixi run check`.
- [ ] Run warnings-as-errors precompilation with unstable API warnings enabled.
- [ ] Run compile-fail fixtures, strict type-policy checks, ontology checks,
      unsafe-boundary audit, README compilation, and API reference coverage.
- [ ] Run all examples and benchmark build targets.
- [ ] Run the complete PTY lifecycle and byte/ANSI short-write regression suites.
- [ ] Compare benchmark results with the recorded 1.0.0 baseline; investigate
      material regressions rather than silently changing thresholds.

### Gate 3 — package and consumer validation

- [ ] Build source and Conda packages from a clean checkout.
- [ ] Verify exact compiler and Moji dependencies in the emitted package
      metadata on all supported targets.
- [ ] Install the package in fresh Pixi environments on macOS ARM64, Linux
      x86-64, and Linux ARM64.
- [ ] Compile and run representative consumers against the installed package,
      without importing the source checkout.
- [ ] Verify root and public subpackage imports, including the editor and
      terminal lifecycle consumer.

### Gate 4 — release candidate

- [ ] Update compatibility, migration, changelog, README, and release docs.
- [ ] Publish no artifact until every platform and consumer gate is green.
- [ ] Use a new immutable compiler-specific package release; the provisional
      next pre-1.0 package version is `0.2.0`.
- [ ] Verify the hosted package from a fresh consumer environment.
- [ ] Merge the completed milestone into `development`; promote to `main`
      only through a separate milestone pull request.

## Current status

**Active — Gate 0 is in progress.** The Moji source migration is underway
in [`zharia/moji#1`](https://github.com/zharia/moji/pull/1), but the
compiler-specific 0.2.0 package is not yet published. No MojoTUI compiler pin
change or 1.2.0 compatibility claim is permitted until that artifact is
available and the full gates above pass.
