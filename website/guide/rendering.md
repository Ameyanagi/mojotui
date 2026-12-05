# Rendering model

MojoTUI uses immediate-mode rendering: widgets are values that draw into a caller-owned buffer or a terminal-prepared frame.

## Pure widget rendering

A widget receives an area and a mutable rendering target. It does not own the terminal, query its dimensions or perform I/O. This keeps widget rendering predictable and testable.

## Frame transactions

For interactive applications, the terminal prepares a stable frame transaction. The application renders into that frame and finishes the transaction. The terminal owns previous and current frame buffers, resize detection, changed-cell diffing, cursor intent and successful presentation.

A frame is temporary. Widgets must not retain it beyond the render operation.

## Determinism

Given the same model, widget state, viewport, theme and terminal capabilities, rendering should produce the same cell buffer. Rendering must not read the clock, query the terminal, perform I/O, use randomness or depend on hidden mutable widget state.

This separation makes headless snapshots meaningful and prevents presentation concerns from leaking into domain logic.

[Architecture details](/mojotui/architecture/rendering-pipeline) · [Testing strategy](/mojotui/quality/testing)
