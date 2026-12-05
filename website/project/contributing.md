# Contributing

Contributions are welcome. The most valuable changes preserve MojoTUI's architectural qualities: Mojo-native APIs, explicit ownership, deterministic rendering, strict typing, bounded behaviour and a narrow unsafe boundary.

## Before changing code

1. Read [ARCHITECTURE.md](https://github.com/zharia/mojotui/blob/main/ARCHITECTURE.md).
2. Review the relevant phase and gate in [PLAN.md](https://github.com/zharia/mojotui/blob/main/PLAN.md).
3. Check [docs/limitations.md](https://github.com/zharia/mojotui/blob/main/docs/limitations.md) and [docs/stability.md](https://github.com/zharia/mojotui/blob/main/docs/stability.md).
4. Treat [the ontology](https://github.com/zharia/mojotui/blob/main/docs/ontology.md) as normative. If package dependencies, ownership or architectural invariants change, update `architecture/ontology.json` and the relevant conformance tests.
5. Add focused tests for behavioural changes.
6. Run `pixi run ontology-check` and `pixi run --locked check`.

Compiler changes require the exact compiler pin, lockfile, package recipe, compatibility documentation and release evidence to move together. Do not weaken warnings-as-errors or static policy to make a migration appear successful.

Keep unsafe and FFI operations in the approved platform boundary. Document invariants and add focused tests. Moving code into C does not remove it from the safety review.

Open an issue for substantial API or architecture proposals before investing in a large implementation.

[Open GitHub Issues](https://github.com/zharia/mojotui/issues) · [View repository](https://github.com/zharia/mojotui)
