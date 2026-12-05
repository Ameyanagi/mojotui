# Terminal API

The `terminal` package owns the presentation boundary: frame transactions, backend contracts, ANSI encoding, capability detection and terminal-session lifecycle. It is the only public layer that should interact with terminal output modes and the platform terminal boundary.

**Import:** `from mojotui.terminal import ...`  
**Convenience import:** public terminal names are re-exported from `mojotui`.

## Backend contract

### `Backend`
Trait implemented by a concrete presentation backend. It defines:

- `capabilities()` — configured `TerminalCapabilities`.
- `viewport()` — observe the current viewport; may raise.
- `resize_viewport(size)` — apply/record a viewport size.
- `present(patch)` — present a validated `FramePatch`; may raise.
- `clear()` and `flush()` — clear and flush output; may raise.

A backend consumes presentation data. It does not own application state or decide widget layout.

## Frame data types

### `CellChange`
One changed cell, containing its point and resolved cell value.

### `FramePatch`
Backend-facing output delta, including cell changes and cursor intent. `validate()` checks patch invariants before it crosses the backend boundary. A patch is not a full buffer and not the authoritative UI model.

### `Frame`
Mutable frame transaction created by a `Terminal`. It exposes `area()`, `render_widget(widget, area)`, `render_stateful_widget(widget, area, state)`, `set_cursor_position(point)`, `hide_cursor()` and `take_buffer()`. The frame is tied to the terminal transaction that created it; it must not be transferred to another terminal.

### `CompletedFrame`
Immutable completed-render result returned after a frame is finished. It represents the completed frame and associated presentation outcome, not an open rendering transaction.

### `diff_frame(before, after)`
Compute a frame patch from two buffers. Areas must be compatible; malformed topology or incompatible frame geometry is rejected.

## Terminal transaction owner

### `Terminal[Backend]`
Generic owner of a concrete backend and the frame-presentation history. Construct with `Terminal(backend)`.

| Member | Contract |
|---|---|
| `viewport()` | Refresh/return current viewport |
| `capabilities()` | Return backend capabilities |
| `begin_frame()` | Begin a new frame transaction |
| `finish_frame(frame)` | Complete and present a frame created by this terminal |
| `present(buffer)` | Convenience path to present a completed buffer |
| `invalidate()` | Invalidate retained presentation history |
| `handle_resize(size)` | Apply a new size and invalidate/refresh as required |
| `clear()`, `flush()` | Forward backend operations |
| `last_frame()` | Inspect last successfully presented buffer |

The terminal commits its retained frame history only after backend presentation succeeds. A failed write must not be treated as a successful presentation.

## Built-in backends

### `HeadlessBackend`
In-memory backend for tests, snapshots and deterministic inspection. It performs no terminal I/O. It exposes `viewport()`, `resize(area)` / `resize_viewport(size)`, `present(patch)`, `clear()`, `flush()` and `cell(point)`. Its default capabilities are deterministic.

### `AnsiBackend`
Full-screen ANSI/POSIX backend. It writes absolute-positioned terminal control and cell output. Construction can use an explicit capability value; otherwise conservative environment hints are detected. `from_terminal(...)` provides the terminal-oriented constructor. It exposes capability/viewport observation, viewport refresh/resize, patch presentation, clear and flush.

### `InlineBackend`
Backend for a fixed-height output region embedded in surrounding terminal content. It uses relative cursor positioning from an anchor. Its width follows observed terminal resizing; its height remains fixed. Unrelated writes to the same output descriptor while active invalidate the anchor. It exposes capability/viewport observation, resize, patch presentation, clear and flush.

## ANSI helpers

### `encode_ansi_diff(before, after)`
Encode a buffer difference as ANSI output.

### `encode_ansi_inline_diff(before, after)`
Encode a buffer difference for inline-region positioning.

### `inline_reserve_sequence(height)`
Return the ANSI sequence used to reserve the inline region.

### `inline_clear_sequence(height)`
Return the ANSI sequence used to clear the inline region.

These helpers encode output; they do not acquire a terminal session or write to a file descriptor.

## Capabilities

### `terminal_capabilities_from_environment(...)`
Derive conservative capability hints from environment inputs. It is useful for backend initialization, not as a hidden dependency of pure rendering.

### `detect_terminal_capabilities()`
Detect conservative capabilities for the current process environment.

For reproducible tests, remote transports and deterministic output, pass `TerminalCapabilities` explicitly rather than depending on environment detection.

## Session lifecycle

### `MouseCapture`
Validated policy for mouse capture: none, clicks, drag tracking or all motion. Use named values.

### `SessionOptions`
Configuration for terminal session entry/exit, including screen mode, mouse capture and keyboard enhancements. Prefer explicit options when application behaviour must be predictable.

### `TerminalSession`
Move-owned terminal session that coordinates raw mode and enabled terminal features such as alternate screen, cursor visibility, bracketed paste, mouse capture and keyboard protocol enhancement.

- Construct with the desired session options.
- `close()` explicitly restores the saved terminal state and may raise.
- Destruction performs best-effort restoration.

Always use structured ownership and explicit close paths. No library can restore state after uncatchable termination such as SIGKILL.

### `session_enter_sequence(options)` and `session_leave_sequence(options)`
Build terminal control sequences for session entry and restoration. These are useful for deterministic tests and protocol inspection; they do not themselves manage OS terminal mode.

## Failure and lifecycle semantics

- Backend methods that interact with the terminal may raise on I/O or invalid state.
- A failed presentation does not advance the last-presented frame.
- Frame identity is terminal-specific.
- Dynamic viewports are refreshed at transaction boundaries; widgets receive the resulting rectangle rather than querying the backend.
- Headless rendering does not require a `TerminalSession`.
- Session cleanup is best-effort on destructor/unwinding paths; explicit `close()` is the deterministic lifecycle operation.

## Exported free functions

- `detect_terminal_capabilities()`
- `terminal_capabilities_from_environment(...)`
- `diff_frame(before, after)`
- `encode_ansi_diff(before, after)`
- `encode_ansi_inline_diff(before, after)`
- `inline_clear_sequence(height)`
- `inline_reserve_sequence(height)`
- `session_enter_sequence(options)`
- `session_leave_sequence(options)`

## Member index

- `Backend`: `capabilities`, `viewport`, `resize_viewport`, `present`, `clear`, `flush`.
- `FramePatch`: `validate`.
- `Frame`: `area`, `render_widget`, `render_stateful_widget`, `set_cursor_position`, `hide_cursor`, `take_buffer`.
- `Terminal`: `viewport`, `capabilities`, `begin_frame`, `finish_frame`, `present`, `invalidate`, `handle_resize`, `clear`, `flush`, `last_frame`.
- `HeadlessBackend`: `capabilities`, `viewport`, `resize`, `resize_viewport`, `present`, `clear`, `flush`, `cell`.
- `AnsiBackend`: `from_terminal`, `capabilities`, `viewport`, `refresh_viewport`, `resize_viewport`, `present`, `clear`, `flush`.
- `InlineBackend`: `capabilities`, `viewport`, `resize_viewport`, `present`, `clear`, `flush`.
- Free functions: `diff_frame`, `encode_ansi_diff`, `encode_ansi_inline_diff`, `inline_clear_sequence`, `inline_reserve_sequence`, `detect_terminal_capabilities`, `terminal_capabilities_from_environment`, `session_enter_sequence`, `session_leave_sequence`.
- `TerminalSession`: `close`.

## Source map

- [Backend and Terminal](https://github.com/zharia/mojotui/blob/main/mojotui/terminal/backend.mojo)
- [Frame types and diff](https://github.com/zharia/mojotui/blob/main/mojotui/terminal/frame.mojo)
- [ANSI encoding](https://github.com/zharia/mojotui/blob/main/mojotui/terminal/ansi.mojo)
- [Capability detection](https://github.com/zharia/mojotui/blob/main/mojotui/terminal/capabilities.mojo)
- [Session lifecycle](https://github.com/zharia/mojotui/blob/main/mojotui/terminal/session.mojo)
- [Terminal architecture guide](/architecture/terminal-backends)
