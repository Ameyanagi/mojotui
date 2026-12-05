# Why MojoTUI?

MojoTUI exists to make capable terminal applications easier to build without hiding the machinery that makes them work.

The terminal is not a nostalgic fallback. It is a durable interface with unusual strengths: automation, remote access, composability, low deployment overhead and direct integration with developer workflows. Yet sophisticated terminal applications often require their authors to assemble rendering, input, terminal lifecycle, widgets and state management from disparate pieces.

MojoTUI brings those concerns into a coherent toolkit designed for Mojo.

## The proposition

**A terminal UI framework should be expressive at the application boundary and explicit at the systems boundary.**

That means:
- Rendering is deterministic and separable from I/O.
- Application state is owned by the application, not hidden inside widgets.
- Terminal lifecycle is explicit and recoverable on ordinary failure paths.
- Widgets compose through Mojo-native static contracts.
- Large collections do work proportional to what is visible.
- Headless rendering is a normal development and testing path.

## What is genuinely distinctive?

### A terminal-owned frame transaction

The terminal owns frame history and presentation. Widgets render into a stable frame; the terminal computes changed-cell patches, handles resize and carries cursor intent. This is a clearer ownership boundary than asking every widget or backend to coordinate screen history.

### Static composition as a design constraint

MojoTUI leans into static generic dispatch and nominal types. The project avoids building its public architecture around dynamic widget objects or runtime escape-hatch types. That keeps composition visible to the compiler and makes API contracts part of the build.

### Headless-first verification

A renderer that can produce a buffer without a terminal can be tested as a pure transformation. Snapshot tests, deterministic fixtures and compile-time tests become ordinary tools rather than awkward substitutes for interactive testing.

### The application model is not an executor

The model/message/update/view structure makes state transitions explicit. Commands and subscriptions describe effects, but the framework does not attempt to replace Mojo's general-purpose asynchronous runtime.

### Useful beyond toy dashboards

MojoTUI includes a substantial editor engine, forms, large-data virtualisation, tables, charts and multiple backend modes. The ambition is to support serious operational and developer-facing software.

## Why this matters

Better terminal tooling reduces the cost of building and maintaining operational software. It can make sophisticated interfaces practical in constrained environments, remote systems, containers and automation-heavy workflows. It also helps the Mojo ecosystem mature: developers gain a native example of how ownership, static composition and explicit effects can shape a reusable UI library.

This is not a claim that every application belongs in a terminal. It is a claim that the terminal deserves excellent tools.

## Inspiration and independence

MojoTUI is informed by [Ratatui](https://ratatui.rs/) and the wider terminal-UI ecosystem. It borrows proven ideas where appropriate, but does not promise Rust or Ratatui source compatibility. Its API and architecture are developed for Mojo.

[Explore the architecture](/mojotui/architecture/overview) · [Start building](/mojotui/guide/quickstart)
