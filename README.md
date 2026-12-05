<!--
  MojoTUI — composable terminal interfaces for Mojo.
  Keep claims aligned with the compiler pin and the verification recorded in PLAN.md.
-->

<div align="center">

# MojoTUI

### Composable terminal interfaces, built natively for Mojo.

**A typed, immediate-mode toolkit for building capable, responsive and testable terminal applications.**

<p>
  <a href="https://zharia.github.io/mojotui/"><img src="https://img.shields.io/badge/docs-mojotui.github.io-70D9F2?logo=githubpages&logoColor=white" alt="Documentation"></a>
  <a href="https://github.com/zharia/mojotui/actions/workflows/ci.yml"><img src="https://github.com/zharia/mojotui/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <img src="https://img.shields.io/badge/Mojo-1.2.0-orange?logo=mojo" alt="Mojo 1.2.0">
  <img src="https://img.shields.io/badge/status-experimental-yellow" alt="Experimental">
  <img src="https://img.shields.io/badge/platforms-Linux%20%7C%20macOS-informational" alt="Linux and macOS">
  <img src="https://img.shields.io/badge/rendering-immediate--mode-blueviolet" alt="Immediate mode rendering">
</p>

<p>
  <a href="https://zharia.github.io/mojotui/">Documentation site</a> ·
  <a href="#why-mojotui">Why MojoTUI?</a> ·
  <a href="#what-makes-it-different">What makes it different</a> ·
  <a href="#quickstart">Quickstart</a> ·
  <a href="#examples">Examples</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#project-status">Project status</a>
</p>

</div>

---

## Give the terminal a first-class interface

The terminal remains one of computing's most durable interfaces: scriptable, composable, automatable, remotely accessible and remarkably economical with system resources. Yet building a polished terminal application still too often means stitching together rendering, input parsing, terminal control, widget state and application logic by hand.

**MojoTUI brings those concerns into a coherent, Mojo-native toolkit.**

It combines an immediate-mode rendering core, explicit terminal ownership, composable widgets and a typed application model. The result is a foundation for terminal software that can be expressive without becoming opaque, interactive without surrendering control, and testable without requiring a live terminal for every test.

MojoTUI takes inspiration from the successful ideas of Ratatui, but does not attempt to reproduce Rust APIs in another language. Its contracts are designed around Mojo's ownership model, static generics and compile-time type checking.

## Why MojoTUI?

We want terminal applications to be more than utilitarian command prompts. They can be serious interfaces for infrastructure, developer tools, operational systems, editors and data-rich workflows.

MojoTUI helps make that possible:

- **Less plumbing, more useful software.** Reusable rendering, terminal, input and widget layers let application authors concentrate on the domain rather than rebuilding terminal machinery.
- **A native home in Mojo.** Static generic contracts and explicit ownership make the framework feel like a Mojo library—not a foreign abstraction wrapped around the language.
- **Interfaces that remain inspectable.** A deterministic rendering model and explicit state transitions make behaviour easier to reason about, reproduce and test.
- **A smaller operational footprint.** Native terminal applications can be deployed in environments where a browser, heavyweight GUI stack or Python runtime is unnecessary.
- **A more accessible systems ecosystem.** Better tooling lowers the cost of building capable terminal interfaces, making high-quality operational software practical for more projects and teams.

The ambition is straightforward: make the terminal a more productive place to build and use software, while keeping the machinery comprehensible to the people who maintain it.

## What makes it different?

### 1. Immediate-mode rendering with terminal-owned frame transactions

Widgets are values that render into a cell buffer. The terminal owns frame history, resize handling, diffing and cursor intent. Applications do not need to coordinate multiple competing copies of the screen.

This separation makes rendering deterministic: given the same model, widget state, viewport, theme and terminal capabilities, the same frame should result.

### 2. Mojo-native static composition

MojoTUI uses typed values, trait-constrained generics and compile-time composition. It does not build its public architecture around dynamic widget objects, `AnyType`, or `PythonObject`.

The point is not type-system ornamentation. It is to make invalid combinations harder to express, keep interfaces explicit, and let the compiler participate in enforcing the framework's contracts.

### 3. Headless rendering is a first-class capability

The rendering core can operate against a headless backend. That enables deterministic buffer snapshots and tests without allocating a terminal session or depending on a particular terminal emulator.

Interactive applications still use real terminal backends—but the renderer itself does not need a terminal to be useful.

### 4. Terminal lifecycle is treated as a responsibility, not an afterthought

Raw mode, alternate-screen state, cursor visibility, bracketed paste and restoration belong to an explicit terminal session. The framework tests lifecycle behaviour through pseudo-terminals (PTYs), including error and interruption paths.

A terminal application should leave the user's shell usable when it exits. That is a basic courtesy, and a surprisingly important engineering constraint.

### 5. Unicode-aware text and useful large-data widgets

Text layout accounts for grapheme clusters and terminal cell width rather than assuming one character equals one column. The widget set includes multiline lists and tables, rich text, adaptive colours, scrollbars, gauges, forms and a lazy `VirtualList`.

The virtual list can navigate 50,000 logical rows without constructing 50,000 rich-text values up front. Work should follow the visible viewport, not the size of the dataset.

### 6. A typed application model, with effects kept outside updates

The application layer follows an explicit model/message/update/view structure. State transitions remain sequential and inspectable; side effects are represented as commands and interpreted outside the update function.

The framework provides application coordination without attempting to become a competing general-purpose asynchronous runtime.

### 7. A real editor foundation

MojoTUI includes a piece-table editor engine and editor widget, with selections, undo/redo, file services, controller hooks and highlighting integration points. The editor is not merely a text box dressed up as a terminal widget.

---

## Feature overview

| Layer | Capabilities |
| --- | --- |
| Rendering core | Cell buffers, clipping, frame transactions, diffing, layout, rich text |
| Text | UTF-8, grapheme-aware operations, terminal-width handling, wrapping |
| Styling | Composable style patches, adaptive colours, monochrome through truecolor |
| Terminal | POSIX terminal sessions, ANSI backend, inline backend, headless backend |
| Input | Incremental key and mouse parsing, resize, focus and bracketed paste events |
| Widgets | Blocks, paragraphs, lists, tables, tabs, gauges, scrollbars, forms, charts |
| Large data | Lazy virtual lists and viewport-aware rendering |
| Application | Typed model, messages, update/view, commands, subscriptions, focus, keymaps |
| Editor | Piece table, multi-selection, undo/redo, file services and editor widget |
| Quality | Unit and compile-fail tests, headless tests, PTY lifecycle tests, strict type and unsafe-boundary checks |

## Examples

MojoTUI includes examples that demonstrate the framework as working applications, not merely isolated widget screenshots.

| Example | What it demonstrates | Run |
| --- | --- | --- |
| Hello | Render a paragraph into a caller-owned buffer | `pixi run mojo run -I . examples/hello.mojo` |
| Counter | The typed application host and `run(app)` | `pixi run counter` |
| Dashboard | Interactive system-monitor-style application | `pixi run dashboard` |
| Editor | UTF-8 editing, selection, history and file operations | `pixi run editor -- notes.txt` |
| Fuzzy picker | Focused query editing and result selection | `pixi run fuzzy` |
| Form | Focus traversal, validation, submit and cancel | `pixi run form` |
| Virtual list | Lazy navigation through 50,000 logical rows | `pixi run virtual-list` |

The editor can also be started without a path to open an in-memory buffer. See the [editor example guide](docs/editor-example.md) for controls, architecture and headless testing.

## Quickstart

### Requirements

- A supported macOS ARM64, Linux x86-64 or Linux ARM64 environment.
- [Pixi](https://pixi.sh/) for the pinned, reproducible Mojo toolchain.
- [Nix with flakes enabled](docs/nix.md) for an optional declarative system development shell.
- A system C compiler and linker for source builds.
- The exact stable Mojo compiler version pinned by this checkout: **1.2.0**.

> **Compiler compatibility matters.** MojoTUI's source and precompiled packages are compiler-version-specific. Do not assume that a package built for one Mojo release can be consumed by another. This checkout pins exact Mojo 1.2.0; see [PLAN.md](PLAN.md) for the migration gates and current verification status.

### Build the checkout

Clone the repository and install the locked environment. If you use Nix, enter the development shell first with `nix develop`; see [Nix development](docs/nix.md). Otherwise, install Pixi directly:

```sh
git clone https://github.com/zharia/mojotui.git
cd mojotui

pixi install --locked
pixi run check
```

Run an example:

```sh
pixi run dashboard
```

Run your own Mojo source file against the checkout:

```sh
pixi run mojo run -I . my_app.mojo
```

### Render a first frame

Widgets are values. A pure renderer can draw directly into a caller-owned `Buffer` without opening a terminal session:

```mojo
from mojotui import Buffer, Line, Paragraph, Rect, Text


def main() raises:
    var area = Rect(0, 0, 24, 3)
    var frame = Buffer(area)
    var message = Paragraph(
        Text.from_line(Line.from_text("hello from Mojo"))
    )
    message.render(area, frame)

    var first_row = String()
    for x in range(area.x, area.right()):
        var cell = frame.cell({x, area.y})
        if not cell.continuation:
            first_row += cell.symbol
    print(first_row)
```

This is the same minimal program available in [examples/hello.mojo](examples/hello.mojo).

## Architecture

MojoTUI separates the deterministic rendering path from terminal I/O and application effects.

```mermaid
flowchart TD
    A["Terminal input"] --> B["Incremental parser"]
    B --> C["Typed events"]
    C --> D["Application message"]
    D --> E["update(model, message)"]
    E --> F["New model"]
    E --> G["Typed commands"]
    G --> H["External adapters"]
    H --> C
    F --> I["view(model)"]
    I --> J["Frame and cell buffer"]
    J --> K["Frame diff"]
    K --> L["Terminal backend"]
    M["Previous frame"] --> K
    N["Headless backend"] --> J
```

The rendering core does not need to know where messages came from or how commands are executed. The terminal host coordinates frames and lifecycle; the application owns its model; adapters deliver effects as messages.

For deeper technical detail, start with [ARCHITECTURE.md](ARCHITECTURE.md) and the normative [ontology](docs/ontology.md). The machine-readable dependency and ownership contract lives in [`architecture/ontology.json`](architecture/ontology.json) and is enforced by `pixi run ontology-check` (also included in `pixi run check`).

## Design commitments

MojoTUI is being developed around a few uncompromising principles:

- **Safe by default:** unsafe and FFI operations are confined to a small, documented platform boundary. Moving code into C does not make it safe; the boundary still requires review and tests.
- **Deterministic rendering:** rendering does not read the clock, query the terminal, perform I/O or depend on hidden mutable widget state.
- **Explicit ownership:** frame, terminal-session and application-state lifetimes are visible in the architecture.
- **Enforceable ontology:** package dependencies form an acyclic graph; pure rendering layers and platform boundaries are checked by the mandatory conformance gate.
- **Bounded work:** event queues and host turns have defined limits; large collections render by viewport.
- **No accidental executor:** the application host coordinates application work but does not replace Mojo's general runtime.
- **Evidence before optimisation:** performance work is benchmarked; complexity is not justified by aesthetic preference.

## Project status

<details>
<summary><strong>Current maturity, compatibility and verification</strong></summary>

MojoTUI is **experimental and pre-1.0**. The public API may change, including through breaking changes, as the language and framework evolve.

- This checkout pins exact stable Mojo **1.2.0**; the compiler pin is not a compatibility claim until the full verification matrix passes.
- The migration package candidate is `0.2.0`; its precompiled `.mojoc` modules must be rebuilt with the exact compiler and are not compiler-independent static libraries.
- Moji 0.2.0 is vendored from [`zharia/moji`](https://github.com/zharia/moji) at a recorded immutable commit. Its source and licences are included in this checkout and compiled as part of MojoTUI; no separately published `mojo-moji` binary package is required.
- The CI workflow is configured for Linux x86-64, Linux ARM64 and macOS ARM64.
- The locked check includes Mojo tests, executable fixtures, PTY lifecycle checks, formatting, warnings-as-errors compilation, static type policy and unsafe-boundary auditing.
- The repository's recorded release evidence and current development status are maintained in [PLAN.md](PLAN.md), [FEASIBILITY.md](FEASIBILITY.md) and [docs/compatibility.md](docs/compatibility.md).

The active compiler milestone is **Mojo 1.2.0**. Compatibility is not claimed until the source, dependency lock, package recipe, examples and full verification matrix agree. See [the modernization plan](PLAN.md#compiler-modernization-mojo-120).

</details>

## Documentation

- [Nix development](docs/nix.md) — flake-based development shell and NixOS compatibility notes.
- [Ontology](docs/ontology.md) — normative concepts, relationships, ownership and architectural invariants.
- [Architecture](ARCHITECTURE.md) — package boundaries and data flow.
- [Plan and roadmap](PLAN.md) — phases, gates, risks and compiler modernization.
- [Feasibility](FEASIBILITY.md) — initial feasibility evidence and go decision.
- [Type-safety policy](TYPE_SAFETY.md) — enforced public API rules.
- [Stability policy](docs/stability.md) — supported and experimental API tiers.
- [Compatibility](docs/compatibility.md) — compiler, dependency, platform and package constraints.
- [Limitations](docs/limitations.md) — known gaps and deliberate non-goals.
- [Backends](docs/backends.md) — terminal ownership and backend contracts.
- [Terminal assumptions](docs/terminals.md) — terminal support and protocol assumptions.
- [Custom widgets](docs/custom-widgets.md) — widget extension contracts.
- [API guide](docs/api.md) — common tasks and public types.
- [Editor guide](EDITOR.md) — editor model and integration points.
- [Editor example](docs/editor-example.md) — interactive editor walkthrough.
- [Runtime boundary](RUNTIME.md) — task-runtime adapter contract.
- [Release process](docs/releasing.md) — source and package release gates.
- [Migration notes](docs/migration.md) — pre-1.0 API changes.

## Contributing

Contributions are welcome. The most useful contributions preserve the project's central qualities: Mojo-native APIs, explicit ownership, deterministic rendering, strict typing, bounded behaviour and a narrow unsafe boundary.

Before proposing a change:

1. Read [ARCHITECTURE.md](ARCHITECTURE.md) and the relevant section of [PLAN.md](PLAN.md).
2. Check [docs/limitations.md](docs/limitations.md) and [docs/stability.md](docs/stability.md) so proposals do not imply unsupported guarantees.
3. Run `pixi run --locked check` and include focused tests for behavioural changes.
4. For compiler or package changes, update the lockfile, compatibility documentation and release evidence together.

Please report bugs and ideas through [GitHub Issues](https://github.com/zharia/mojotui/issues).

## Acknowledgements

MojoTUI is informed by the design work of [Ratatui](https://ratatui.rs/) and the wider terminal-UI ecosystem. It borrows proven ideas where they are useful while developing an API and architecture native to Mojo.

---

<div align="center">

**Build thoughtful interfaces for the terminal. Build them in Mojo.**

<sub>MojoTUI — composable, typed and testable terminal applications.</sub>

</div>
