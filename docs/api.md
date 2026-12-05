# API map

Import common types from `mojotui`. Subpackages remain available when an
application wants narrower imports.

| Task | Public API |
| --- | --- |
| Geometry and layout | `Point`, `Size`, `Rect`, `Margin`, `Constraint`, `ConstraintKind`, `Direction`, `Layout`, `Flex` |
| Cells and styling | `Cell`, `Color`, `ColorKind`, `ColorProfile`, `TerminalAppearance`, `TerminalCapabilities`, `ProfiledColor`, `AdaptiveColor`, `ModifierSet`, `Style`, `StylePatch`, `Buffer`, `BufferWrite`, `BufferDifference` |
| Rich text | `Span`, `Line`, `Text`, `render_line`, `render_text`; all three values implement `Widget` |
| Stateless widgets | `Block`, `BorderType`, `Padding`, `TitlePosition`, `Paragraph`, `Fill`, `Ratio`, `Gauge`, `LineGauge`, `Sparkline`, `BarChart`, `Chart`, `Axis`, `Dataset`, `GraphKind`, `Marker`, `Tabs`, `Clear` |
| Stateful widgets | `List`, `VirtualList`, `ListLineProvider`, `ListRenderContext`, `HighlightSpacing`, `Table`, `TableSelection`, `Scrollbar`, `ScrollbarSymbols`, `Editor`, `TextInput`, `TextArea` and their state types |
| Render transactions | `Frame`, `CompletedFrame`, `Terminal` |
| Terminal output | `FramePatch`, `AnsiBackend`, `InlineBackend`, `HeadlessBackend`, `detect_terminal_capabilities`, `terminal_capabilities_from_environment` |
| Terminal lifecycle | `TerminalSession`, `SessionOptions`, `MouseCapture` |
| Input | `InputLimits`, `InputParser`, `InputEvent`, `KeyCode`, `KeyModifiers`, `KeyEventKind`, `KeyEvent`, `MouseKind`, `MouseButton`, `MouseEvent`, `PasteEvent` |
| Polling | `PosixReactor`, `ReactorPoll` |
| Application state | `Application`, `InitResult`, `ApplicationRuntime`, `UpdateResult`, `ControlFlow`, `MessageQueue` |
| Effects | `Command`, `Subscription`, `OperationTracker`, `CancellationToken` |
| Runtime bridge and host | `RuntimeAdapter`, `NoopAdapter`, `RuntimeScope`, `ApplicationHost`, `TerminalApplicationHost`, `HostSchedule`, `HostStep`, `run` |
| Focus and input mapping | `FocusManager`, `Keymap`, `KeyChord`, `HitMap` |
| Editor data | `Document`, `SelectionSet`, `EditorEngine`, `EditorCommand`, `EditorCommandKind`, `ControllerActionKind`, `WrapMode`, `LineEnding` |
| Editor services | `LocalFileService`, `Clipboard`, `MemoryClipboard`, `Osc52Clipboard` |

## Detailed API reference

The package-level API reference is published in the [documentation site](https://zharia.github.io/mojotui/reference/api-map). It covers every name re-exported by the top-level package, organised by its owning subpackage:

- Core: geometry, layout, buffers, cells, colour, capabilities, styles and widget traits.
- Text: rich-text values, rendering and Unicode width functions.
- Widgets: basic, collection, chart, data and navigation widgets.
- Terminal: backend contract, frame transactions, built-in backends, ANSI helpers and session lifecycle.
- Events: typed input variants, parser limits, incremental parsing and POSIX readiness.
- Application: application contract, effects, operations, subscriptions, runtime adapters, clocks, message queue, focus, hit testing, keymaps and hosts.
- Editor: document, revision and markers, edit history, selections, commands, controllers, highlighting, file and clipboard services, and editor widget.
- Forms: text input, text area, checkbox and button.

The reference pages include direct links to the defining Mojo modules. Exact compiler-facing declarations remain defined by those source modules.

## List container alias

The widget `List` shares its name with `std.collections.List`. When both are
needed, alias the standard library container at import, as
`examples/dashboard.mojo` does:

```mojo
from std.collections import List as MojoList
```

Functions that can fail declare `raises`. The compiler checks trait constraints
and concrete associated types before execution. Semantic choices use nominal
values such as `Alignment`, `Direction`, `Flex`, `ScrollbarOrientation`,
`WrapMode`, and `EnqueueResult`; they are not interchangeable with raw `Int`
values. This includes keyboard and mouse tags, editor command and persistence
kinds, colors, style modifiers, and border sets. `ListState.selected` and
`TableState.selected` are `Optional[UInt]`; other optional payloads likewise use
`Optional` instead of a sentinel.

`Style` is a resolved cell style. `StylePatch` carries only requested changes,
including independent modifier additions and removals, and patches compose with
later changes taking precedence. Both types, plus `Span` and `Line`, provide
chainable `bold()`, `italic()`, `dim()`, `underlined()`, `reversed()`,
`crossed_out()`, `fg()`, and `bg()` shorthand. `Buffer.set_string()` returns
`BufferWrite`, so callers can observe clipping; it never writes half of a wide
grapheme.
`Color.BLACK` through `Color.WHITE` and `Color.BRIGHT_BLACK` through
`Color.BRIGHT_WHITE` name the 16 standard ANSI palette entries.
`Buffer.resize()` retains only complete cell footprints and `Buffer.merge()`
overlays one complete buffer after growing to their union.
`Buffer.differences()` returns row-major `BufferDifference` values containing
both resolved cells and rejects buffers with different areas.
`Buffer.validate_topology()` rejects malformed storage and orphaned wide-cell
leaders or continuations. `FramePatch.validate()` protects third-party backend
boundaries, and frames are accepted only by the `Terminal` that created them.
`Rect.centered(width, height)` clamps requested extents and centers them with
odd remainders biased toward the left and top.

`ColorProfile` distinguishes monochrome, ANSI-16, ANSI-256, and truecolor
targets. `TerminalAppearance` distinguishes light, dark, and unknown
backgrounds. `ProfiledColor` owns an explicit fallback for every profile;
`ProfiledColor.from_rgb()` deterministically derives xterm palette fallbacks.
`AdaptiveColor` selects light, dark, or explicit unknown-appearance intent and
then resolves it for `TerminalCapabilities`:

```mojo
var accent = AdaptiveColor(
    ProfiledColor.from_rgb(80, 40, 160),
    ProfiledColor.from_rgb(80, 200, 255),
)
var style = Style(foreground=accent.resolve(capabilities))
```

The two-color constructor uses its dark alternative for unknown appearance;
pass a third `ProfiledColor` to choose a separate unknown fallback. Resolution
returns a normal `Color`. Cells, buffers, diffs, and snapshots never contain
adaptive intent.

`Layout` follows Ratatui's non-legacy constraint priorities and six flex modes,
including `Flex.SPACE_EVENLY` and `Flex.SPACE_AROUND`. Constructor keywords are
available for concise Mojo code; `margin()`, `horizontal_margin()`,
`vertical_margin()`, `spacing()`, and `flex()` provide familiar builders. See
the [fixture-backed compatibility contract](layout-compatibility.md) for the
intentional exclusions.

Rich-text `Span.style` is a `StylePatch`, so a paragraph background, a span
foreground, and a selection modifier compose instead of erasing one another.
Use `Span.resolved_style(base)` when a caller needs the final cell style.

Use `Span.raw()` / `Span.styled()` / `Span.patched()`, `Line.raw()` /
`Line.styled()`, and
`Text.raw()` / `Text.styled()` for concise construction. `Line.append()` and
`Text.append()` build richer values, while `width()` and `Text.height()` expose
terminal dimensions. `Text` constructors split newline-delimited input into
logical lines; `aligned()` applies alignment to a line or all text lines.
`Span.write()` and `Line.write()` return the same explicit `BufferWrite`
outcome as a buffer string write. Rendering any of `Span`, `Line`, or `Text`
through `render_widget()` clips safely; `Text` renders logical lines without
implicit wrapping. `Paragraph` owns wrapping behavior.
When a grapheme is wider than the requested wrap width, wrapping preserves it
on a dedicated logical line; rendering then clips it rather than emitting half
of the glyph.

`Paragraph` word-wraps without flattening span styles, can preserve or trim
boundary whitespace, scrolls in both axes, and applies line alignment.
`Block.with_padding()` supports independent edges; blocks select plain,
rounded, double, or thick borders and top/bottom aligned titles. Lists support
multiline items, scroll padding, repeated highlight symbols, and explicit
highlight spacing. Tables support multiline row heights, headers, footers,
scroll padding, and row/column/cell selection. `Fill` accepts exactly one
single-column grapheme so repeated painting cannot corrupt wide-cell state.

For a large uniform one-row collection, implement `ListLineProvider` and render
`VirtualList(provider^)` with the same `ListState` used by `List`. Construction
move-owns the provider, so an application-owned dataset is transferred rather
than deep-copied; a temporary provider needs no `^`. The provider's
`item_count()` is the logical size; `line(context)` is called at most once for
each visible row and never for an off-screen row. A zero-width content region
does not request a line. `ListRenderContext` carries the
logical index, item count, viewport offset/height/row, optional selection, and
the derived `selected` flag; invalid collection, viewport, and selection bounds
raise at construction. This makes cursor-sensitive highlights and previews
possible without storing one `Line` or `ListItem` per result. Static generic
dispatch preserves Mojotui's no-type-erasure contract. `VirtualList` is
intentionally one row per item; retain `List` for multiline items.

`Gauge` and `LineGauge` accept `Ratio`, whose constructor rejects NaN and values
outside zero through one; `Ratio.percent()` validates an integer percentage.
Custom scrollbars accept a `ScrollbarSymbols` pair whose track and thumb are
each exactly one grapheme and one terminal column.

`Application.init()` returns `InitResult`, allowing startup commands alongside
the initial model. Subscriptions and terminal input/tick/resize mapping hooks
default to no work. `UpdateResult.exit()` requests orderly loop shutdown.
`ApplicationHost` coordinates a typed runtime adapter, sequential application
state, and terminal frames without owning a platform session.
`TerminalApplicationHost` additionally owns the terminal session, POSIX
reactor, incremental parser, and their cleanup; `SessionOptions` selects
fullscreen or inline-compatible behavior, while `MouseCapture` selects clicks,
drag tracking, all motion, or no mouse capture. `KeyCode.F1` through
`KeyCode.F12` represent terminal function keys. A `RuntimeAdapter` declares one
`ApplicationType`, so its effect inputs and message outputs are proven to match
the application at compile time. `HostSchedule` independently tracks opt-in
ticks, Escape resolution, frame cadence, and optional adapter deadlines. Host turns
retain lossless adapter backlogs, process a bounded message batch, reconcile
subscriptions once, and coalesce only latest-value tick and resize messages.

Kitty keyboard disambiguation and event-type reporting are progressive session
enhancements enabled by default through `SessionOptions.keyboard_enhancement`.
Supporting terminals report `KeyEvent.kind` as press, repeat, or release and
avoid legacy Escape ambiguity; terminals without the protocol harmlessly ignore
the session push and pop sequences. Pass a `KeyEvent` directly to
`Keymap.resolve` to accept presses and repeats while ignoring releases without
disturbing an in-progress key sequence. The `KeyChord` overload remains useful
for synthetic semantic input; non-keymap control handlers can use
`KeyEvent.is_activation()` directly.

Every backend implements `capabilities()`, and `Terminal.capabilities()`
forwards that configured value. `HeadlessBackend` defaults deterministically to
ANSI-16 on a dark background with synchronized output disabled. ANSI and inline
backends detect conservative environment hints unless their `capabilities`
constructor argument is set. Known mode-2026 terminals set
`TerminalCapabilities.synchronized_output`, causing each nonempty presentation
to be bracketed as one synchronized update.

See [API stability tiers](stability.md) for the supported foundation,
experimental ecosystem, and internal platform boundary.

## Top-level export inventory

The top-level `mojotui` namespace re-exports the following names from the owning subpackages. This inventory is checked against `mojotui/__init__.mojo`; the package-specific reference pages explain their roles and principal members.

### `mojotui.core`

`AdaptiveColor`, `Buffer`, `BufferDifference`, `BufferWrite`, `Cell`, `Color`, `ColorKind`, `ColorProfile`, `Constraint`, `ConstraintKind`, `Direction`, `Flex`, `Layout`, `Margin`, `ModifierSet`, `Point`, `ProfiledColor`, `Rect`, `Size`, `Style`, `StylePatch`, `TerminalAppearance`, `TerminalCapabilities`, `StatefulWidget`, `Widget`, `render_stateful_widget`, `render_widget`.

### `mojotui.text`

`Alignment`, `Line`, `Span`, `Text`, `codepoint_width`, `grapheme_width`, `render_line`, `render_text`, `text_width`, `unicode_version`.

### `mojotui.widgets`

`Axis`, `BarChart`, `Block`, `BorderType`, `Borders`, `Clear`, `Chart`, `Dataset`, `Fill`, `Gauge`, `GraphKind`, `HighlightSpacing`, `LineGauge`, `List`, `ListItem`, `ListLineProvider`, `ListRenderContext`, `ListState`, `Marker`, `Paragraph`, `Padding`, `Ratio`, `Row`, `Scrollbar`, `ScrollbarOrientation`, `ScrollbarState`, `ScrollbarSymbols`, `Sparkline`, `Table`, `TableSelection`, `TableState`, `Tabs`, `TitlePosition`, `VirtualList`.

### `mojotui.terminal`

`AnsiBackend`, `Backend`, `CellChange`, `CompletedFrame`, `Frame`, `FramePatch`, `HeadlessBackend`, `InlineBackend`, `MouseCapture`, `SessionOptions`, `Terminal`, `TerminalSession`, `detect_terminal_capabilities`, `diff_frame`, `encode_ansi_diff`, `encode_ansi_inline_diff`, `inline_clear_sequence`, `inline_reserve_sequence`, `session_enter_sequence`, `session_leave_sequence`, `terminal_capabilities_from_environment`.

### `mojotui.event`

`FocusEvent`, `InputEvent`, `InputLimits`, `InputParser`, `KeyCode`, `KeyEvent`, `KeyEventKind`, `KeyModifiers`, `MouseButton`, `MouseEvent`, `MouseKind`, `PasteEvent`, `PosixReactor`, `ReactorPoll`, `UnknownEvent`, `KeyChord`, `KeyResolution`, `Keymap`, `KeymapState`.

### `mojotui.app`

`Application`, `ApplicationHost`, `ApplicationRuntime`, `CancellationToken`, `Clock`, `Command`, `ControlFlow`, `EnqueueResult`, `FocusId`, `FocusManager`, `Hit`, `HitMap`, `HostSchedule`, `HostStep`, `InitResult`, `KeyChord`, `KeyResolution`, `Keymap`, `KeymapState`, `ManualClock`, `MessageClass`, `MessageQueue`, `NoopAdapter`, `OperationId`, `OperationResult`, `OperationTracker`, `RuntimeAdapter`, `RuntimeScope`, `Subscription`, `SubscriptionDelta`, `SubscriptionTracker`, `SystemClock`, `TerminalApplicationHost`, `UpdateResult`, `accept_operation_result`, `dispatch`, `render_application`, `run`, `subscriptions`.

### `mojotui.editor`

`Clipboard`, `ControllerActionKind`, `CursorMotion`, `Document`, `DocumentRevision`, `Edit`, `Editor`, `EditorCommand`, `EditorCommandKind`, `EditorControllerAction`, `EditorEngine`, `EditorState`, `FileMetadata`, `HighlightRange`, `HighlightRequest`, `HighlightSnapshot`, `HighlightState`, `LineEnding`, `LoadedFile`, `LocalFileService`, `MarkerAffinity`, `MarkerId`, `MemoryClipboard`, `Osc52Clipboard`, `PieceSource`, `SaveOptions`, `Selection`, `SelectionSet`, `TextPosition`, `WrapMode`, `clipboard_round_trip`, `default_editor_keymap`, `display_column`, `emacs_editor_keymap`, `encode_base64`, `execute_editor_command`, `move_selection_left`, `move_selection_right`, `move_selection_vertical`, `move_vertical`, `next_grapheme_offset`, `offset_for_display_column`, `osc52_copy_sequence`, `previous_grapheme_offset`, `selected_text`, `terminal_text_input_command`, `text_input_action`, `vim_insert_keymap`, `vim_normal_keymap`.

### `mojotui.forms`

`Button`, `Checkbox`, `TextArea`, `TextInput`, `execute_text_input_command`.

The package-level website reference pages are organised at [API by package](https://zharia.github.io/mojotui/reference/api-map). Each page is intended to document the public symbol inventory, principal methods, semantics and source locations for its package.
