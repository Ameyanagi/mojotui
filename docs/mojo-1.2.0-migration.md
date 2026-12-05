# Mojo 1.2.0 migration

## Objective

Move MojoTUI from exact stable Mojo 1.0.0 to exact stable Mojo 1.2.0 without
weakening its type, warning, determinism, test, package, or platform contracts.
The release-note audit below was completed against the official Mojo 1.1.0
and 1.2.0 notes and the complete MojoTUI/Moji source build. The compiler
warnings-as-errors and unstable-API gates, full CI, and three-platform package
consumer checks provide the executable validation; source review records
feature-specific non-applicability where MojoTUI does not use an affected API.
This migration also replaces the separately compiled Moji package with a
source-vendored dependency compiled in the same compiler environment.

Engineering changes are developed on dedicated branches and consolidated in
`milestone/mojo-1.2.0`. Promotion to `main` is a separate milestone pull
request and requires explicit authorisation.

## Dependency decision

Moji 0.2.0 is available in
[`zharia/moji`](https://github.com/zharia/moji), at immutable commit
`6cdab9d08cd7390f8e5ee0b9f61d64340f90c44e`.

MojoTUI vendors the complete `src/moji/` package at repository root as
`moji/`, retaining both upstream licence files. The exact source provenance
is recorded in [`moji/UPSTREAM.md`](../moji/UPSTREAM.md).

This is deliberate:

- MojoTUI and Moji are compiled by the same exact Mojo compiler.
- The package build emits both `moji.mojoc` and `mojotui.mojoc` into the
  same package library directory.
- The emitted MojoTUI package has no external `mojo-moji` runtime dependency.
- The vendored source is present in Git archives and clean source builds; no
  submodule initialisation or mutable network fetch is required.
- Upstream updates are explicit source changes with a reviewed commit pin,
  not an unconstrained dependency resolution.

The source copy is a snapshot, not a claim that the two repositories share a
release lifecycle. Update it only by reviewing a specific upstream commit,
copying the complete package and licences, and changing the provenance record.

## Baseline and constraints

- Current package version for this migration: `0.2.0`.
- Compiler: exact stable Mojo `1.2.0`.
- Vendored Unicode/text dependency: Moji `0.2.0`.
- Supported targets: `osx-arm64`, `linux-64`, and `linux-aarch64`.
- Precompiled `.mojoc` files are compiler-specific and must be rebuilt with
  the pinned compiler.
- No external `mojo-moji` package is installed or declared.

## Upstream migration evidence

Review both release notes, because this is a 1.0.0 → 1.2.0 migration and the
1.1.0 removals are cumulative:

- [Mojo 1.1.0 release notes](https://mojolang.org/releases/v1.1.0/)
- [Mojo 1.2.0 release notes](https://mojolang.org/releases/v1.2.0/)

### Mojo 1.1.0 audit

- [x] Reject implicit variable declarations; walrus assignment must target an
      existing variable. Full source, examples, tests, and benchmarks compile
      under Mojo 1.2.0.
- [x] Remove any remaining `read` argument convention; use `imm`. The
      warnings-as-errors precompile gate passes.
- [x] Audit unified-closure changes and remove legacy closure parameter forms.
      No affected standard-library closure parameter form remains in project
      source; the benchmark harness compiles under 1.2.0.
- [x] Audit `@parameter` syntax; no legacy `@parameter if/for` or parametric
      closure decorator is used in the project source.
- [x] Audit removed standard-library names and aliases, including
      `UnsafeMaybeUninit`, `InlineArray`, pointer/origin aliases, and removed
      overloads. Targeted source scan found no occurrences; compiler validation
      covers the complete source, examples, tests, and benchmarks.
- [x] Audit old pointer spellings and deprecated APIs under the project's
      warnings-as-errors policy. The unstable-API warnings-as-errors precompile
      gate passes; unsafe FFI is confined to the POSIX boundary.
- [x] Replace deprecated `as_c_string_slice()` with
      `as_c_string_span()` where used.
- [x] Confirm no dependency uses the removed public async task API or
      `.mojopkg` artifacts. The vendored Moji package and all project targets
      compile from source; no async task API or precompiled legacy package is
      part of the dependency graph.

### Mojo 1.2.0 audit

- [x] Confirm no mutation is attempted through `StringSpan`; removed
      `MutStringSpan` / `MutStringSlice` names are absent from project source.
      The project uses no mutable string-span API.
- [x] Replace pointer-and-length byte hashing with `hash_bytes()` and use
      `std.hash` where applicable. No raw pointer-and-length byte hashing or
      legacy `std.hashlib` import exists in the project; no migration was
      necessary.
- [x] Audit empty tuple type positions: use `Tuple[]`; `()` denotes a tuple
      value. No empty-tuple type position requires migration; all targets
      compile with the new parser.
- [x] Audit asynchronous spellings. No `async` / `await` code or public async
      task API is used; the host remains synchronous and runtime-neutral.
- [x] Audit remaining FFI character assumptions for target-specific `c_char`
      signedness. The POSIX boundary uses explicit `c_int`, `c_short`,
      `c_uint`, and target-selected `c_uint`/`c_ulong` types; no `c_char`
      ABI assumption remains. Linux ARM64 and the other supported targets pass.
- [x] Review pattern matching only where it improves clarity; new syntax is
      not a migration requirement. No pattern-matching rewrite was needed.

## Migration sequence and gates

### Gate 0 — dependency source and provenance

- [x] Obtain Moji source compatible with Mojo 1.2.0.
- [x] Pin the source to an immutable upstream commit.
- [x] Vendor the complete package and both upstream licences.
- [x] Remove the separately compiled package from workspace dependencies.
- [x] Add and verify consumer tests for the vendored public Moji API in source and installed-package environments.

### Gate 1 — compiler and source migration

- [x] Pin exact Mojo 1.2.0 in `pixi.toml`.
- [x] Regenerate `pixi.lock` using Pixi; never edit the lock manually.
- [x] Update the Conda recipe to compile vendored Moji and MojoTUI with exact
      Mojo 1.2.0.
- [x] Update release-contract and package-metadata checks for source provenance
      and the absence of an external Moji runtime package.
- [x] Resolve compiler diagnostics without suppressing warnings or weakening
      strict typing; the full CI suite passes.
- [x] Keep raw pointers and FFI confined to the audited platform boundary;
      ABI-sensitive corrections are covered by the passing regression suite.

### Gate 2 — source validation

- [x] Run the complete locked `pixi run check`.
- [x] Run warnings-as-errors precompilation with unstable API warnings enabled
      for both Moji and MojoTUI.
- [x] Run compile-fail fixtures, strict type-policy checks, ontology checks,
      unsafe-boundary audit, README compilation, and API reference coverage.
- [x] Run all examples and benchmark build targets.
- [x] Run the complete PTY lifecycle and byte/ANSI short-write regression suites.
- [x] Build benchmark targets in CI.
- [x] Compare measured benchmark results with the recorded 1.0.0 baseline;
      preserve the four-round paired results and 101-sample collection distributions. No implementation regression is sufficiently repeatable to justify speculative widget changes.

### Gate 3 — package and consumer validation

- [x] Ensure the clean source archive includes the vendored Moji source.
- [x] Build source and Conda packages from clean source archives.
- [x] Verify exact compiler metadata and both compiled Mojo modules in the
      emitted package on all supported targets.
- [x] Install the package in fresh environments on macOS ARM64, Linux x86-64,
      and Linux ARM64.
- [x] Compile and run representative consumers against the installed package,
      without importing the source checkout.
- [x] Verify root and public subpackage imports, including editor, widgets,
      forms, event parsing, file services, and terminal session APIs.

### Gate 4 — release candidate

- [x] Update compatibility, migration, changelog, README, and release docs.
Do not publish a release until every platform and consumer gate is green.

The release workflow in this repository publishes a GitHub source archive.
It builds and validates Conda packages in CI, but does not publish them to a
hosted channel.

A hosted channel does exist at
[`Ameyanagi/mojo-channel`](https://github.com/Ameyanagi/mojo-channel), but its
current publisher is **not compatible with this fork's 0.2.0 candidate**:

- Its build workflow checks out `Ameyanagi/mojotui`, not this repository
  (`zharia/mojotui`). The candidate commit promoted here is therefore not the
  source revision that the channel workflow would build.
- Its source and artifact validators currently require exact Mojo `1.0.0`
  metadata. This candidate requires exact Mojo `1.2.0`.
- Its hosted-consumer workflow can verify MojoTUI, but only after the package
  has been published through that channel's reviewed artifact-PR process.

Do not dispatch the channel publisher for this candidate until the source
repository/ref contract and exact-compiler validation have been updated and
tested in `Ameyanagi/mojo-channel` (or an equivalent authorised publication
path is established). A hosted publication is not complete until the exact
package is installed and its consumer smoke test passes on all three native
platforms.

The source archive remains independently publishable through this repository's
tag workflow. The release owner must explicitly choose whether to publish that
source release first or hold publication until the hosted Conda path is ready.

Promotion to `main` was completed through PR #9, with explicit
authorisation. The merge commit is
`e7295ea9b1b16019138f4daa5c25d5ed8b1c6cde`.

## Current status

**Engineering validation and the manual 1.1/1.2 source audit are complete — final release review remains.**
Moji is vendored at immutable upstream commit
`6cdab9d08cd7390f8e5ee0b9f61d64340f90c44e`; the Pixi lock was regenerated by
Pixi. The full source, Nix, package/consumer, and clean-source-archive validations
passed for macOS ARM64, Linux x86-64, and Linux ARM64 before promotion.
PRs #1–#8 were consolidated in `milestone/mojo-1.2.0`; PR #9 promoted that
milestone to `main` at merge commit
`e7295ea9b1b16019138f4daa5c25d5ed8b1c6cde`. The source-artifact smoke and Nix
workflows passed on that merge commit; the full CI workflow also completed
successfully. The repeated release comparison and 101-sample
collection follow-up are recorded in the benchmark report.

The remaining release gates are final release metadata review and an explicit
decision to publish the GitHub source archive now or hold publication for
hosted Conda distribution. The
existing hosted channel is not yet compatible with this fork's source location
or Mojo 1.2.0 compiler pin; see the distribution gate above. No package or
source release has been published.
