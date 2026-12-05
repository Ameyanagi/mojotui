# Nix development

MojoTUI includes a Nix flake that supplies the system-level development tools
around the project's existing Pixi workspace.

Pixi remains the source of truth for the Mojo compiler, Moji, rattler-build,
and project dependencies. The flake does not replace `pixi.lock`.

## Supported systems

- Linux x86-64 (`x86_64-linux`)
- Linux ARM64 (`aarch64-linux`)
- macOS ARM64 (`aarch64-darwin`)

## Quick start

With Nix and flakes enabled:

```sh
nix develop
pixi install --locked
pixi run --locked check
```

Run an example with `pixi run dashboard`.

You can also use the development shell directly from GitHub:

```sh
nix develop github:zharia/mojotui
```

## Locking the Nix input

The flake follows the NixOS 26.11 nixpkgs channel. Resolve and commit the
generated lock file before relying on a fixed nixpkgs revision:

```sh
nix flake lock
git add flake.lock
```

Use `nix flake update` for deliberate dependency updates. Review lock-file
changes independently of the Pixi lock-file changes.

## CI coverage

The dedicated Nix workflow evaluates the flake and enters the development shell on Linux x86-64, Linux ARM64, and macOS ARM64. It checks Nix formatting with `nixfmt-tree` and Treefmt's `--fail-on-change` mode.

## NixOS compatibility

Mojo is installed by Pixi from the Modular/Conda channels. Those upstream
binaries are not built specifically for NixOS. A NixOS host must provide
compatibility for conventional Linux ELF interpreters and shared libraries,
commonly through its `nix-ld` configuration.

See the repository's [Nix setup and compatibility notes](https://github.com/zharia/mojotui/blob/main/docs/nix.md)
for further detail.
