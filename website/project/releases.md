# Release policy

MojoTUI is pre-1.0. Breaking API changes may occur in minor releases and require migration notes.

## Exact compiler compatibility

Each release must name and pin one exact tested stable Mojo release. The package recipe, Pixi manifest, lockfile and release notes must agree.

## Release gates

A release candidate should pass the locked source test suite, compile-fail and type-policy fixtures, formatting and warnings-as-errors compilation, PTY lifecycle coverage, unsafe-boundary audit, package build and metadata validation, and fresh-prefix installed-package consumer tests on each supported platform.

## Source and binary artifacts

The tagged source archive is canonical. A precompiled package is compiler-specific and may be published only after the package recipe and consumer tests prove the exact compatibility contract.

[Release process](https://github.com/zharia/mojotui/blob/main/docs/releasing.md)
