# Core API

The `core` package defines backend-independent geometry, layout, cell storage, styling and widget contracts. It is the foundation on which text and widgets are built. It does not open a terminal or perform terminal I/O.

**Import:** `from mojotui.core import ...`  
**Convenience import:** the same public names are re-exported from `mojotui`.

## Geometry

### `Point`
An integer column/row coordinate. Construct with `Point(x, y)`; `translated(dx, dy)` returns a shifted point; `equals(other)` compares coordinates.

### `Size`
A width/height pair. `is_empty()` identifies a zero extent; `area()` returns the cell count and raises on overflow; `equals(other)` compares dimensions.

### `Rect`
A terminal-cell rectangle with origin and extent. Construct with `Rect(x, y, width, height)` or `Rect.from_size(size)`.

| Member | Contract |
|---|---|
| `size()` | Return a `Size` for the rectangle |
| `right()`, `bottom()` | Return the exclusive right/bottom boundary |
| `is_empty()`, `area()` | Test emptiness or compute area (may raise on overflow) |
| `contains(point)` | Test point membership |
| `intersects(other)`, `intersection(other)` | Test or compute overlap |
| `inset(horizontal, vertical)` | Inset by symmetric edge amounts |
| `centered(width, height)` | Produce a clamped, centred rectangle |
| `translated(dx, dy)` | Return a shifted rectangle |
| `union(other)` | Smallest rectangle containing both |
| `equals(other)` | Compare geometry |

Coordinates and extents are terminal columns and rows, not pixels. Rectangle right and bottom edges are exclusive.

## Layout

### `Margin`
Symmetric horizontal and vertical margins. `Margin(horizontal, vertical)` or `Margin.uniform(value)`.

### `ConstraintKind`
Nominal tag identifying a constraint's allocation rule. Use the named constants supplied by the type; do not substitute raw integers.

### `Constraint`
A validated sizing request. Factory methods:

- `Constraint.length(value)` — fixed extent.
- `Constraint.minimum(value)` / `maximum(value)` — lower/upper bounds.
- `Constraint.percentage(value)` — proportional percentage.
- `Constraint.ratio(numerator, denominator)` — proportional rational constraint.
- `Constraint.fill(weight=1)` — weighted use of remaining space.

Invalid values and invalid ratios raise during construction.

### `Direction` and `Flex`
Nominal values selecting horizontal/vertical allocation and remaining-space distribution. Use the named constants, including the supported space-evenly and space-around modes, rather than integer literals.

### `Layout`
A one-dimensional constraint allocator. Construct with `Layout.horizontal(constraints, ...)` or `Layout.vertical(constraints, ...)`; then configure with `with_margin` / `margin`, `with_uniform_margin`, `horizontal_margin`, `vertical_margin`, `with_spacing` / `spacing`, and `with_flex` / `flex`. `split(area)` returns one `Rect` per constraint.

The allocator is bounded and deterministic; it is not a general Cassowary solver. See the [fixture-backed compatibility contract](https://github.com/zharia/mojotui/blob/main/docs/layout-compatibility.md).

## Cell and buffer

### `Cell`
One terminal-grid cell. It stores a grapheme symbol, its display width, resolved style and continuation state. Factories include `Cell.blank()`, `Cell.trailing(style)` and `Cell.from_grapheme(...)`. `is_valid()` checks cell-local invariants; `equals` compares cells; `apply_style_patch` and `patched_style` apply compositional styling.

A multi-column grapheme is represented by a leader and continuation cell(s). Do not manipulate continuation cells as independent printable characters.

### `BufferWrite`
Outcome returned by text-writing operations. It reports how much content was accepted/clipped and whether the complete requested write fit. Inspect this result when clipping matters; writes never leave half a wide grapheme.

### `BufferDifference`
One row-major cell difference, carrying the coordinate and before/after cell values.

### `Buffer`
Dense row-major storage over a `Rect`. Construct with `Buffer(area)`.

| Member | Contract |
|---|---|
| `len(buffer)` | Number of stored cells |
| `contains(point)`, `cell(point)` | Bounds check and cell lookup; lookup raises out of bounds |
| `set_cell(point, cell)` | Replace a cell while preserving grapheme topology; returns whether written |
| `set_grapheme(...)`, `set_string(...)` | Write complete graphemes/text and return `BufferWrite` |
| `fill(area, cell)`, `clear()` | Fill a region or clear the buffer |
| `patch_style(area, patch)` | Apply a style patch to cells in a region |
| `resize(area)` | Resize while retaining only complete cell footprints |
| `merge(other)` | Overlay another buffer after growing to their union |
| `differences(other)` | Return row-major differences; raises if areas differ |
| `changed_cell_count(other)` | Count differing cells |
| `validate_topology()` | Raise if storage or wide-cell leader/continuation topology is malformed |

Buffer operations clip to the buffer rectangle. `merge` and `resize` preserve complete grapheme footprints rather than creating orphaned continuations.

## Colour, capabilities and styling

### `ColorKind` and `Color`
Nominal colour representation. Use `Color.default()`, `Color.indexed(index)` (validated), or `Color.rgb(red, green, blue)`. `index()` exposes the palette index for indexed colours; `equals` compares values. Standard ANSI palette constants are available on `Color`.

### `ColorProfile`
Validated target colour profile: monochrome, ANSI-16, ANSI-256 or truecolor. It governs how profiled colour intent is resolved.

### `TerminalAppearance`
Validated background appearance: light, dark or unknown. It is a capability input, not a theme.

### `TerminalCapabilities`
Explicit presentation facts/configuration. `conservative()` supplies cautious defaults; `headless()` supplies deterministic headless defaults; `equals(other)` compares capability values. Capabilities are passed into resolution and must not be queried from widget rendering.

### `ProfiledColor`
A colour with explicit fallback values for supported profiles. `from_rgb(r,g,b)` derives deterministic xterm fallbacks; `plain()` constructs a plain profile mapping; `resolve(profile)` returns a concrete `Color`.

### `AdaptiveColor`
Light/dark/unknown-appearance colour intent. Construct with light and dark `ProfiledColor` values and optionally an explicit unknown-appearance value. `resolve(capabilities)` returns a concrete `Color`. The two-argument form uses its dark alternative for unknown appearance.

### `ModifierSet`
Bit-set value for style modifiers. Supports union (`|` and `union`), `contains`, `without` and `is_empty`. Use named modifier constants.

### `Style`
Resolved cell style: foreground, background and modifier set. `Style.plain()` is the neutral style. Chain `bold()`, `italic()`, `dim()`, `underlined()`, `reversed()`, `crossed_out()`, `fg(color)`, `bg(color)`; use `has`, `patched`, `apply_patch` and `equals` for inspection/composition.

### `StylePatch`
Composable style intent. It records changes, including independent modifier additions/removals. It has the same chainable style shorthand, plus `from_style(style)`, `resolved(base)` and `then(next)`. Later patches take precedence. A patch is not itself a resolved cell style.

## Widget contracts

### `Widget`
Trait for a value that can render itself into an explicitly supplied rectangle and mutable buffer:

```mojo
trait Widget:
    def render(self, area: Rect, mut buffer: Buffer)
```

### `StatefulWidget`
Trait for a widget whose interaction state is supplied by the caller. Its associated `State` type is explicit; rendering receives mutable state and may raise.

### `render_widget(widget, area, buffer)`
Generic helper to invoke a `Widget` implementation.

### `render_stateful_widget(widget, area, buffer, state)`
Generic helper to invoke a `StatefulWidget` implementation with caller-owned state.

## Failure and ownership notes

- Geometry is value data; it does not allocate a screen.
- `Buffer` owns its cell storage. Widgets borrow it during rendering.
- Out-of-bounds reads, invalid validated values, arithmetic overflow and malformed buffer topology are reported through `raises` where specified.
- Core values and rendering contracts are backend-independent. Terminal sessions, terminal detection and I/O belong to `terminal`, not `core`.

## Exported generic functions

- `render_widget(widget, area, buffer)`
- `render_stateful_widget(widget, area, buffer, state)`

## Unicode cell-width foundation

The internal `mojotui.core.unicode` module owns scalar and grapheme measurement because the `Cell` validity invariant depends on it. The public compatibility functions remain available through `mojotui.text` and the top-level package; they are documented in the [Text API](text).

## Member index

This is the public member index for the core exported types; private helpers and underscore-prefixed implementation members are intentionally excluded.

- `Point`: `translated`, `equals`.
- `Size`: `is_empty`, `area`, `equals`.
- `Rect`: `from_size`, `size`, `is_empty`, `area`, `right`, `bottom`, `contains`, `intersects`, `intersection`, `inset`, `centered`, `translated`, `union`, `equals`.
- `Margin`: `uniform`.
- `Constraint`: `length`, `minimum`, `maximum`, `percentage`, `ratio`, `fill`.
- `Layout`: `horizontal`, `vertical`, `with_margin`, `with_uniform_margin`, `margin`, `horizontal_margin`, `vertical_margin`, `with_spacing`, `spacing`, `with_flex`, `flex`, `split`.
- `Color`: `default`, `indexed`, `rgb`, `index`, `equals`.
- `ModifierSet`: `union`, `contains`, `without`, `is_empty`.
- `Style`: `plain`, `has`, `bold`, `italic`, `dim`, `underlined`, `reversed`, `crossed_out`, `fg`, `bg`, `patched`, `apply_patch`, `equals`.
- `StylePatch`: `plain`, `bold`, `italic`, `dim`, `underlined`, `reversed`, `crossed_out`, `fg`, `bg`, `from_style`, `resolved`, `then`.
- `TerminalCapabilities`: `conservative`, `headless`, `equals`.
- `ProfiledColor`: `from_rgb`, `plain`, `resolve`.
- `AdaptiveColor`: `resolve`.
- `Cell`: `blank`, `trailing`, `from_grapheme`, `is_valid`, `equals`, `apply_style_patch`, `patched_style`.
- `Buffer`: `contains`, `cell`, `set_cell`, `set_grapheme`, `set_string`, `fill`, `clear`, `patch_style`, `resize`, `merge`, `differences`, `changed_cell_count`, `validate_topology`, plus `len`.
- `Widget` and `StatefulWidget`: `render`; use `render_widget` and `render_stateful_widget` for generic dispatch.

## Source map

- [Geometry](https://github.com/zharia/mojotui/blob/main/mojotui/core/geometry.mojo)
- [Layout](https://github.com/zharia/mojotui/blob/main/mojotui/core/layout.mojo)
- [Buffer and cell](https://github.com/zharia/mojotui/blob/main/mojotui/core/buffer.mojo) · [Cell](https://github.com/zharia/mojotui/blob/main/mojotui/core/cell.mojo)
- [Style](https://github.com/zharia/mojotui/blob/main/mojotui/core/style.mojo) · [Capabilities](https://github.com/zharia/mojotui/blob/main/mojotui/core/capabilities.mojo)
- [Widget contracts](https://github.com/zharia/mojotui/blob/main/mojotui/core/widget.mojo)
