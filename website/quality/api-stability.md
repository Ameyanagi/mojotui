# API stability

MojoTUI is experimental and pre-1.0. The stability tiers below describe the project's change policy; they are not a promise of 1.0 source compatibility.

## Supported foundation

The `core`, `text`, `widgets` and `terminal` APIs form the supported foundation. Their documented behaviour, ownership rules and safety invariants are protected by tests.

Breaking changes are reserved for a pre-1.0 minor release, require migration notes and should preserve a clear replacement path unless the old behaviour is unsafe or incorrect. This tier includes buffers, layout, styles, rich text, adaptive colours, frame transactions, widget contracts, backend contracts and terminal sessions.

## Experimental ecosystem

The `event`, `app`, `editor`, `forms` and file/clipboard service APIs are experimental. They are typed and tested, but may change in any pre-1.0 minor release as Mojo's runtime and application patterns mature.

This tier includes input parsing, the POSIX reactor, application hosts, runtime adapters, editor operations, form controls and service interfaces. Changes should still be documented and accompanied by migration guidance when a mechanical replacement exists.

## Internal boundary

Private names, implementation details, test fixtures and modules under `mojotui/platform` are not extension APIs and have no source-compatibility promise. The platform boundary remains subject to the project's unsafe allowlist and integration tests.

## Compiler compatibility is a separate question

API stability does not imply compiler portability. Every checkout and precompiled package targets an exact Mojo release. A package built for one compiler release must not be assumed compatible with another.

See [compiler and platform compatibility](/quality/compatibility), the repository's [full stability policy](https://github.com/zharia/mojotui/blob/main/docs/stability.md), and the [pre-1.0 migration notes](https://github.com/zharia/mojotui/blob/main/docs/migration.md).
