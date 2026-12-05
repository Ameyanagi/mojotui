# Release policy

MojoTUI is pre-1.0. Breaking API changes may occur in minor releases and require migration notes. Release status must be judged from immutable tags and tested artifacts, not from the version number in a working tree.

## Current distribution status

The fork's current source checkout is pinned to Mojo 1.0.0. The upstream 0.1.2 package was compiled for that compiler, but it is not a binary build of every subsequent commit in this fork. A fork-specific binary package must be built, tested and published before it can be advertised as such.

The tagged source archive is the canonical release artifact. Precompiled packages are compiler-specific and must identify the exact tested Mojo version.

## Exact compiler compatibility

Each release must name and pin one exact tested stable Mojo release. The Pixi manifest, lockfile, package recipe, runtime metadata and release notes must agree. A compiler upgrade is a coordinated source, dependency, packaging and documentation migration.

## Release gates

A release candidate should pass the locked source test suite, compile-fail and type-policy fixtures, formatting and warnings-as-errors compilation, PTY lifecycle coverage, unsafe-boundary audit, package build and metadata validation, and fresh-prefix installed-package consumer tests on each supported platform.

## Source and binary artifacts

The tagged source archive is canonical. A precompiled package is compiler-specific and may be published only after the package recipe and consumer tests prove the exact compatibility contract.

See the [changelog](https://github.com/zharia/mojotui/blob/main/CHANGELOG.md), [release process](https://github.com/zharia/mojotui/blob/main/docs/releasing.md), [compatibility statement](/quality/compatibility) and [API stability policy](/quality/api-stability).
