# Compatibility

Mojotui `0.1.2` is tested with stable Mojo `1.0.0` and Moji `0.1.0`. Both are
exact runtime dependencies of the precompiled Conda artifact because `.mojoc`
compatibility is compiler-specific.

## Mojo 1.2.0 migration status

Mojo 1.2.0 modernization is active on the dedicated
`milestone/mojo-1.2.0` branch. This release remains the supported baseline until
the migration is complete. The current `mojo-moji==0.1.0` package is built
against Mojo 1.0.0; a Moji package rebuilt for Mojo 1.2.0 is a hard prerequisite
before this project can safely change its compiler pin. See the
[Mojo 1.2.0 migration gates](mojo-1.2.0-migration.md).

Supported native targets are:

- Linux x86-64 (`linux-64`)
- Linux ARM64 (`linux-aarch64`)
- macOS ARM64 (`osx-arm64`)

The `mojo-mojotui` package is ahead-of-time compiled, but stable Mojo 1.0 links
the compiler runtime dynamically. Mojotui therefore does not describe the
artifact as a fully static or dependency-free binary. Applications should keep
the hosted Mojotui channel, Modular MAX channel, and conda-forge in that order
and install the exact release they test.

Mojotui is pre-1.0. Supported foundation APIs follow the policy in
[stability.md](stability.md); experimental application, editor, event, and form
APIs may change in a later pre-1.0 minor release with migration notes.
