# Quickstart

This guide gets the repository's current source checkout running. It deliberately uses the locked source environment: the fork's current source is newer than the separately published upstream binary package.

## Requirements

- macOS ARM64, Linux x86-64 or Linux ARM64.
- [Pixi](https://pixi.sh/).
- A system C compiler and linker for source builds.
- Exact stable Mojo **1.0.0**, installed through the repository's locked Pixi environment.

> [!WARNING]
> MojoTUI is compiler-version-specific. The current checkout targets exact Mojo 1.0.0. The published upstream 0.1.2 package also targets Mojo 1.0.0, but it is not a binary release of this fork's current source. Do not assume compatibility with Mojo 1.2.0 or another compiler release. The 1.2.0 modernization is tracked in [the repository plan](https://github.com/zharia/mojotui/blob/main/PLAN.md#compiler-modernization-mojo-120).

## Clone and install

```sh
git clone https://github.com/zharia/mojotui.git
cd mojotui
pixi install --locked
```

## Verify the checkout

```sh
pixi run --locked check
```

The check task runs the repository's test and quality gates, including compile-time policy and unsafe-boundary checks. Consult [the CI workflow](https://github.com/zharia/mojotui/actions/workflows/ci.yml) for the current platform matrix and run results.

## Run an example

```sh
pixi run dashboard
```

Other examples:

```sh
pixi run counter
pixi run editor -- notes.txt
pixi run fuzzy
pixi run form
pixi run virtual-list
```

## Use the source checkout

```sh
pixi run mojo run -I . my_app.mojo
```

## Next steps

- [Build your first application](/guide/first-application)
- [Understand the rendering model](/guide/rendering)
- [Explore widgets](/guide/widgets)
- [Review compiler and platform compatibility](/quality/compatibility)
- [Browse the public API map](/reference/api-map)
