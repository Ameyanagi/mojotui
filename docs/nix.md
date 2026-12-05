# Nix development environment

MojoTUI provides a Nix flake for a declarative *system-tooling* layer around
its existing Pixi workspace. Pixi remains authoritative for the Mojo compiler,
Moji, rattler-build, and the project task environment; Nix does not duplicate
or replace the Conda/Pixi dependency lock.

## Supported systems

The development shell is defined for:

- Linux x86-64 (`x86_64-linux`)
- Linux ARM64 (`aarch64-linux`)
- macOS ARM64 (`aarch64-darwin`)

These match the repository's supported native development targets. The flake
provides Pixi, Git, Python, compiler/build utilities, and the platform libraries
needed by native tooling.

## Enter the development shell

With Nix and flakes enabled:

```sh
nix develop
pixi install --locked
pixi run --locked check
```

Run an example:

```sh
pixi run dashboard
```

You can also enter the shell without changing the current directory:

```sh
nix develop github:zharia/mojotui
```

## Locking

The flake tracks the NixOS 26.11 nixpkgs channel. On first use, Nix resolves
that input and writes `flake.lock`. Commit the generated lock file so all
contributors and CI use the same nixpkgs revision:

```sh
nix flake lock
git add flake.lock
```

Update the pinned Nix dependencies deliberately with:

```sh
nix flake update
```

Review the resulting lock-file diff before committing it. The Pixi
environment remains independently locked by `pixi.lock`.

## NixOS note

Pixi installs Mojo and its compiler runtime from the Modular/Conda channels.
Those upstream binaries are not built specifically for NixOS. On NixOS, the
host must provide compatibility for conventional Linux ELF interpreters and
shared libraries (commonly through the system's `nix-ld` configuration).
The flake supplies development libraries but cannot enable a system-level
NixOS module on behalf of the user.

## Continuous integration

The dedicated Nix workflow evaluates the flake and enters the development shell on Linux x86-64, Linux ARM64, and macOS ARM64 for pushes and pull requests. It checks all Nix files with the `nixfmt-tree` formatter using Treefmt's `--fail-on-change` and `--no-cache` CI mode. This validates the Nix environment independently of the Pixi test matrix.

The **Update Nix flake lock** workflow runs weekly and can also be started manually from the Actions tab. It checks out `development`, refreshes the pinned Nix inputs, evaluates the flake, smoke-tests the Linux development shell, and checks formatting. When `flake.lock` changes, it opens or updates a dedicated pull request against `development` and explicitly dispatches the full CI and cross-platform Nix workflows against that branch. Review and merge the resulting pull request into `development`; promotion to `main` remains a separate milestone decision.

## Formatting and inspection

Format all Nix files with:

```sh
nix fmt
```

Check formatting without modifying files (the same check used in CI):

```sh
nix fmt -- --fail-on-change --no-cache
```

Inspect the resolved inputs and outputs with:

```sh
nix flake metadata
nix flake show
```

The flake is intentionally a development-shell definition, not a Nix package
for the MojoTUI library. A packaged MojoTUI derivation should be introduced
only when the Mojo compiler and its distribution model can be represented
reliably as build inputs rather than relying on a mutable external toolchain.
