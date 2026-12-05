# Releasing

Mojotui uses an immutable source tag. The shared
[`Ameyanagi/mojo-channel`](https://github.com/Ameyanagi/mojo-channel) is the
intended hosted Conda distribution, while Conda-forge is a transitive dependency
channel. **Release caveat for this fork's 0.2.0 candidate:** the current channel
publisher targets `Ameyanagi/mojotui` and exact Mojo `1.0.0`; this candidate
is in `zharia/mojotui` and requires exact Mojo `1.2.0`. The channel path must
not be used until that cross-repository contract is corrected and verified.
See [the Mojo 1.2.0 migration release gate](mojo-1.2.0-migration.md).

1. Update the workspace, recipe, lockfile, changelog, compatibility, and
   security policy. Regenerate `pixi.lock` through Pixi; never edit it manually.
2. Run `pixi run --locked check`, `pixi run --locked package`, and
   `bash scripts/check-package-metadata.sh` from a clean release candidate.
3. Merge only after all three native source/package CI targets pass.
4. Create an annotated `vX.Y.Z` tag at the tested `main` commit. The release
   workflow checks the peeled target, `origin/main` ancestry, exact dependency
   metadata, and dated changelog before testing the source archive.
5. For this 0.2.0 candidate, do **not** dispatch the central channel
   workflow: its current source checkout and compiler-version contract do not
   match this fork. Publish the source archive only if that distribution choice
   is explicitly approved. Hosted Conda publication requires a separately
   reviewed channel-repository change followed by exact clean installs and
   consumer smoke tests on all three native platforms.

Never move a published tag or overwrite a channel artifact. A correction uses
a new patch version; `0.1.1` follows this rule because `0.1.0` was already
published with overly broad runtime metadata.

## Source archive handoff

Both the pull-request smoke workflow and the release workflow call
`scripts/source-artifact.sh` to create a single Git archive, compute its SHA-256,
verify the downloaded checksum, and extract the required source files. The
archive contains committed sources and no Git checkout metadata. Restoration
requires a fresh destination directory so stale sources cannot contaminate
the extracted artifact.

Every PR restores that artifact on Linux x86-64, Linux ARM64, and macOS ARM64,
installs the locked Pixi environment in the extracted directory, and runs
`pixi run --locked source-artifact-check`. That check precompiles the extracted
library with warnings as errors, then runs the package consumer in a fresh
directory against the resulting `.mojoc`, without importing checkout sources.
Releases additionally run the full source and Conda package checks before
publishing. `pixi run --locked source-artifact-test` tests the shared handoff,
including rejection of a corrupt checksum before any extraction.
