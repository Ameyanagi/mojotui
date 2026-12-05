# Compatibility

MojoTUI `0.2.0` targets exact stable Mojo `1.2.0`. Moji `0.2.0` is vendored from the upstream source repository and compiled from source as part of the MojoTUI package. The vendored snapshot is recorded in `moji/UPSTREAM.md` and retains its upstream MIT and Apache-2.0 licences.

The package does not depend on a separately published `mojo-moji` Conda artifact. Its build compiles `moji.mojoc` and `mojotui.mojoc` against the same exact compiler and installs both in the package's Mojo library directory. This avoids mixing compiler-specific precompiled artifacts from independently released packages.

## Supported native targets

- Linux x86-64 (`linux-64`)
- Linux ARM64 (`linux-aarch64`)
- macOS ARM64 (`osx-arm64`)

The `mojo-mojotui` package is ahead-of-time compiled, but Mojo's compiler runtime remains a runtime dependency. The package is not described as a fully static or dependency-free binary.

Mojotui is pre-1.0. Supported foundation APIs follow the policy in [stability.md](stability.md); experimental application, editor, event, and form APIs may change in a later pre-1.0 minor release with migration notes.
