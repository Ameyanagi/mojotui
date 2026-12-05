# Compatibility

Compatibility is an explicit release property, not an inference from source syntax or a successful local compile.

## Current compiler and package

The current fork checkout is pinned to exact stable Mojo **1.0.0** and Moji **0.1.0**. The published upstream 0.1.2 package was compiled for that exact compiler release. It is not a binary distribution of every subsequent commit in this fork.

Do not change the compiler pin in isolation. The manifest, lockfile, Conda recipe, package metadata, source code, examples and installed-consumer tests must move together.

## Supported platforms

| Platform | Architecture | Current support statement |
| --- | --- | --- |
| Linux | x86-64 | Supported and exercised in CI |
| Linux | ARM64 | Supported and exercised in CI |
| macOS | ARM64 | Supported and exercised in CI |
| Windows | — | Unsupported; the current terminal boundary is POSIX-based |

A configured CI matrix is not itself proof that the latest commit has passed. Consult the live [CI workflow](https://github.com/zharia/mojotui/actions/workflows/ci.yml) for the status of a particular revision.

## Mojo 1.2.0 modernization

The fork has a tracked modernization workstream. It includes compiler diagnostics and API migration, dependency and package recipe alignment, lockfile regeneration, complete test and PTY verification, and fresh consumer-package tests.

No Mojo 1.2.0 compatibility should be claimed until those gates have passed and a matching package has been released.

[Compiler modernization plan](https://github.com/zharia/mojotui/blob/main/PLAN.md#compiler-modernization-mojo-120) · [Terminal and platform support](https://github.com/zharia/mojotui/blob/main/docs/terminals.md) · [API stability policy](https://github.com/zharia/mojotui/blob/main/docs/stability.md)
