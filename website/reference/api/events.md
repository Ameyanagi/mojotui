# Input and event API

The `event` package turns terminal input bytes and readiness observations into typed events. It deliberately stops short of deciding what those events mean to an application.

**Import:** `from mojotui.event import ...`  
**Convenience import:** public event names are re-exported from `mojotui`.

## Keyboard values

### `KeyCode`
Validated nominal key identifier. It covers character and named keys, including terminal function keys F1–F12. Use named constants or the provided constructors; do not use arbitrary integer sentinels.

### `KeyModifiers`
Validated modifier bit set. `contains(modifier)` tests a modifier; `union(modifier)` combines modifiers. Use named modifier constants.

### `KeyEventKind`
Nominal key action kind: press, repeat or release. Terminals without keyboard event-type reporting may only supply legacy press-like observations.

### `KeyEvent`
Typed keyboard observation containing key code, modifiers and event kind. Factories include `character(...)` and `named(...)`. `is_char(text)` tests a character key; `is_activation()` tests common activation keys.

Pass a full `KeyEvent` to `Keymap.resolve` when available. This allows the keymap to accept press/repeat and ignore release events without losing pending sequence state.

## Other input values

### `PasteEvent`
A bracketed-paste payload, preserving pasted text as a distinct event rather than pretending it is a sequence of key presses.

### `FocusEvent`
Terminal focus observation, carrying whether focus was gained or lost.

### `MouseKind`
Validated mouse action kind, including press/release/motion/scroll semantics supported by the parser.

### `MouseButton`
Validated mouse button identity.

### `MouseEvent`
Mouse observation with action kind, button, coordinates and modifier information.

### `UnknownEvent`
Preserves an unrecognised terminal input sequence. This allows callers to log or inspect unsupported protocol input without silently treating it as a known key.

### `InputEvent`
Closed event variant containing the supported keyboard, paste, focus, mouse and unknown event payloads. Pattern-match on the variant to handle each case.

## Incremental parser

### `InputLimits`
Bounds parser resource use and accepted sequence/paste sizes. `InputLimits.defaults()` provides the default limits; `validate()` rejects invalid configurations.

### `InputParser`
Move-owned incremental byte-stream parser. Construct with optional `InputLimits`.

| Method | Contract |
|---|---|
| `feed(bytes)` | Append bytes and return all complete events currently parseable |
| `flush_escape()` | Resolve a pending ambiguous Escape sequence when the host's timeout expires |
| `finish()` | Signal end of stream and return any final events that can be resolved |
| `pending_byte_count()` | Inspect buffered incomplete input |

The parser accepts partial sequences across calls. It must be driven with bounded input and configured limits. If the parser encounters a fatal unusable state, it reports the error rather than continuing with corrupted framing.

It recognises common CSI/SS3 keyboard sequences, SGR mouse, bracketed paste, focus events and Kitty keyboard enhancement where available. Unknown sequences are represented as `UnknownEvent` where recoverable.

## POSIX readiness

### `ReactorPoll`
Result of one readiness wait, describing observed input/wakeup readiness.

### `PosixReactor`
Move-owned POSIX descriptor reactor used by the interactive host. `wait(timeout_ms)` waits for input or wakeup readiness and returns `ReactorPoll`; `read_events(...)` and `read_wakeup(limit=4096)` read the corresponding available data. It is an OS boundary, not an application event dispatcher.

## Event-to-message boundary

An `InputEvent` is an observation from the terminal. It is not automatically an application `Message`. The application or host hook maps input into its own typed message, which then enters the sequential application update loop.

This separation allows the same application model to receive messages from keyboard input, timers, files, network adapters or tests without coupling domain logic to terminal escape sequences.

## Key-sequence mapping

The event package also owns generic contextual key-sequence mapping:

- `KeyChord`: comparable projection of a parsed key event.
- `KeymapState[A]`: caller-owned pending sequence and timeout state.
- `Keymap[A]`: typed action bindings, contextual fallback and sequence timeout.
- `KeyResolution[A]`: resolved actions plus pending/consumed status.

`Keymap` resolves typed `KeyEvent` values or explicit `KeyChord` values. It produces actions; it does not dispatch them or mutate an application model. The legacy `mojotui.app.keymap` module re-exports these same types for compatibility.

## Member index

- `KeyModifiers`: `contains`, `union`.
- `KeyChord`: `from_event`, `character`, `equals`.
- `KeymapState`: `clear`.
- `Keymap`: `bind`, `bind_key`, `resolve`, `flush`.
- `KeyResolution`: carries resolved actions and pending/consumed flags.
- `KeyEvent`: `character`, `named`, `is_char`, `is_activation`.
- `InputLimits`: `defaults`, `validate`.
- `InputParser`: `pending_byte_count`, `feed`, `flush_escape`, `finish`.
- `ReactorPoll`: carries the readiness result for the wait operation.
- `PosixReactor`: `wait`, `read_events`, `read_wakeup`.

## Source map

- [Input types and parser](https://github.com/zharia/mojotui/blob/main/mojotui/event/input.mojo)
- [POSIX reactor](https://github.com/zharia/mojotui/blob/main/mojotui/event/reactor.mojo)
- [Application model](/architecture/application-model)
- [Keymap API](application)
