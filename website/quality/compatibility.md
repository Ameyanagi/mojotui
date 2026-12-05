# Compatibility

Compatibility is an explicit release property, not an inference from source syntax.

## Current compiler pin

The current fork checkout is pinned to exact stable Mojo **1.0.0**. The published upstream 0.1.2 package was compiled for that exact release. Compiler-specific packages must not be treated as compiler-independent static libraries.

## Platforms

The configured CI matrix covers Linux x86-64, Linux ARM64 and macOS ARM64. A configured matrix is not itself proof that the latest commit has passed. Consult the live [CI workflow](https://github.com/zharia/mojotui/actions/workflows/ci.yml).

## Mojo 1.2.0 modernization

The fork has a tracked modernization workstream. It includes compiler diagnostics and API migration, dependency and package recipe alignment, lockfile regeneration, complete test and PTY verification, and fresh consumer-package tests.

No Mojo 1.2.0 compatibility should be claimed until those gates have passed and a matching package has been released.

[Compiler modernization plan](https://github.com/zharia/mojotui/blob/main/PLAN.md#compiler-modernization-mojo-120)
