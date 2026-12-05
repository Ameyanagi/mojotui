# Widgets API

The `widgets` package contains reusable visual components. Widgets are values composed during view evaluation and rendered into a caller-owned buffer. Stateful widgets receive persistent state from the caller; the widget value itself is not the state owner.

**Import:** `from mojotui.widgets import ...`  
**Convenience import:** public widget names are re-exported from `mojotui`.

## Basic composition

### `Borders`
Validated bit-set describing which block edges are drawn. Supports union (`|`) and `contains`. Use named border constants.

### `BorderType`
Validated border glyph style selector (plain, rounded, double or thick variants). Use named constants.

### `TitlePosition`
Validated top/bottom title placement selector.

### `Padding`
Independent horizontal/vertical inset values. `Padding.symmetric(horizontal=0, vertical=0)` is the convenience constructor.

### `Block`
Decorative container with optional borders, title, border type, title position and padding. Its main API includes:

- `Block(...)` / `Block.bordered(...)` construction.
- `with_padding(padding)`
- `with_border_type(border_type)`
- `with_title_position(position)`
- `title_bottom(title)`
- `has_border(border)`
- `inner(area)` — calculate the content rectangle after border and padding.
- `render(area, buffer)`

A block renders its decoration; compose content separately into `inner(area)`.

### `Clear`
Widget that clears the supplied region to blank cells. Useful when layering overlays.

### `Fill`
Widget that paints an area with a repeated one-column grapheme. The constructor validates that the symbol is exactly one grapheme and one terminal column so repetition cannot corrupt wide-cell topology.

### `Paragraph`
Text widget with optional block, wrapping, scrolling and alignment. Configure with `with_block`, `wrap(trim=True, word=True)`, `without_wrap()`, `scroll(vertical=0, horizontal=0)` and `alignment(alignment)`. Render with `render(area, buffer)`.

Wrapping preserves span styles. The paragraph owns wrapping behaviour; rendering a `Text` value directly does not implicitly wrap it.

## Collection widgets

### `ListItem`
One logical list item, backed by `Text`. Construct from `Text`, `Line` (`from_line`) or a string (`from_text`, optionally styled). `height()` reports its logical line count. List items may be multiline.

### `HighlightSpacing`
Validated policy for spacing between the highlight marker and item content. Use its named values.

### `ListState`
Caller-owned selection and viewport state. Construct with optional selected index and offset. Methods:

- `select(index, item_count)` — select or clear a selection and normalize bounds.
- `next(item_count)`, `previous(item_count)` — move selection.
- `ensure_visible(item_count, viewport_height)` — adjust offset to expose selection.

The selected index is `Optional[UInt]`; `None` means no selection.

### `List`
Stateful list widget supporting multiline items, scroll padding, highlight symbols and highlight spacing. Construct from a collection of `ListItem` values and render with a mutable `ListState`. The list normalizes selection and viewport state against the current item count.

### `ListRenderContext`
Immutable context passed to lazy list providers. It exposes the logical item index, total item count, viewport offset/height/row, optional selection and derived selected status. Construction validates collection, viewport and selection bounds.

### `ListLineProvider`
Static generic trait for a lazy one-line item source:

```mojo
trait ListLineProvider(Copyable, Deinitable, Movable):
    def item_count(self) -> Int
    def line(self, context: ListRenderContext) raises -> Line
```

### `VirtualList[Provider]`
Stateful, lazy list for uniform one-row collections. It uses the same `ListState` as `List`. Construction move-owns the provider, so ownership of the data source transfers rather than being deep-copied. The provider's `line(context)` is called at most once for each visible row and is never called for off-screen rows; zero-width content does not request a line. Use `List` for multiline items.

### `Row`
Table row containing cell content. Construct from cells/lines or use `Row.from_lines`. Row height is derived from its multiline cell content.

### `TableSelection`
Validated selector describing whether row, column or cell selection is active. Use its named variants.

### `TableState`
Caller-owned table selection and scroll state. Supports row `select`, `next`, `previous`, `ensure_visible`, plus `select_column`, `next_column` and `previous_column`. Row and column selections use optional indices.

### `Table`
Stateful table with columns, optional header/footer, scroll padding, multiline row heights and row/column/cell selection. `with_header(...)` and `with_footer(footer, style)` return configured table values. Render with mutable `TableState`.

## Data widgets

### `Ratio`
Validated floating-point fraction in the inclusive range zero through one. Construct with `Ratio(value)` or `Ratio.percent(integer)`; `value()` returns the normalized fraction. NaN and out-of-range values raise.

### `Gauge`
Horizontal proportional gauge. Construct with a `Ratio` and optional label/style/block configuration. `Gauge.labeled(ratio, ...)` is a convenience constructor. Render with `render(area, buffer)`.

### `LineGauge`
Compact line-based proportional gauge. Uses `Ratio`; render with `render(area, buffer)`.

### `Sparkline`
Compact sequence visualization for ordered scalar samples. Render with `render(area, buffer)`.

### `BarChart`
Categorical bar visualization. Its `validate()` method checks data/configuration before rendering; invalid chart input raises. Render with `render(area, buffer)`.

## Charts

### `Marker`
Validated plot marker selector used by datasets.

### `GraphKind`
Validated dataset rendering kind (for example line or scatter). Use named values.

### `Axis`
Chart axis configuration, including numeric bounds, title and labels. `validate()` checks the axis; `lower()`, `upper()`, `title()` and `labels()` expose its configured values.

### `Dataset`
Series data plus name, graph kind, marker and style. `validate()` checks series invariants. Accessors `xs()`, `ys()`, `name()`, `kind()`, `marker()` and `style()` expose its data/configuration.

### `Chart`
Widget combining datasets with x/y axes. Construct with `Chart(datasets, x_axis, y_axis)`; inspect with `datasets()`, `x_axis()`, `y_axis()`; render with `render(area, buffer)`. Chart data is expressed in numeric coordinates and mapped into the available terminal grid.

## Navigation widgets

### `Tabs`
Horizontal tab-label widget. Construct from tab labels and selection/style configuration; render with `render(area, buffer)`. Selection state is generally owned by the application model.

### `ScrollbarOrientation`
Validated horizontal/vertical orientation selector.

### `ScrollbarState`
Caller-owned scroll position and content/viewport extent. `maximum_position()` computes the largest valid offset; `normalize()` clamps state; `next(amount=1)` and `previous(amount=1)` move the offset.

### `ScrollbarSymbols`
Validated pair of track/thumb glyphs. Both must be one grapheme and exactly one terminal column. Factories `vertical()` and `horizontal()` provide standard symbol sets.

### `Scrollbar`
Stateful scrollbar widget. Construct with orientation and optional symbols; `Scrollbar.horizontal(...)` is the horizontal convenience constructor. Render with mutable `ScrollbarState`.

## Rendering and state rules

- Stateless widgets implement `Widget`; stateful widgets implement `StatefulWidget`.
- Pass state explicitly to `render_stateful_widget` or the frame's stateful rendering method.
- Widget rendering receives a rectangle and buffer; it does not acquire terminal modes, read input or execute application effects.
- Collection state must be normalized when item counts or viewport dimensions change.
- Multi-column graphemes are treated as complete cell footprints. Do not write arbitrary wide symbols into repeated-fill or scrollbar glyph slots.

## Exported names

The package exports the following widget and support types: `Axis`, `BarChart`, `Block`, `BorderType`, `Borders`, `Clear`, `Chart`, `Dataset`, `Fill`, `Gauge`, `GraphKind`, `HighlightSpacing`, `LineGauge`, `List`, `ListItem`, `ListLineProvider`, `ListRenderContext`, `ListState`, `Marker`, `Paragraph`, `Padding`, `Ratio`, `Row`, `Scrollbar`, `ScrollbarOrientation`, `ScrollbarState`, `ScrollbarSymbols`, `Sparkline`, `Table`, `TableSelection`, `TableState`, `Tabs`, `TitlePosition` and `VirtualList`.

## Member index

- `Borders`: `contains` and bitwise union.
- `Padding`: `symmetric`.
- `Block`: `bordered`, `with_padding`, `with_border_type`, `with_title_position`, `title_bottom`, `has_border`, `inner`, `render`.
- `Clear`, `Fill`, `Paragraph`: `render`; `Paragraph` also has `with_block`, `wrap`, `without_wrap`, `scroll`, `alignment`.
- `ListItem`: `from_line`, `from_text`, `height`.
- `ListState`: `select`, `next`, `previous`, `ensure_visible`.
- `ListLineProvider`: `item_count`, `line`.
- `VirtualList`, `List`: `render`.
- `Row`: `from_lines`.
- `TableState`: `select`, `next`, `previous`, `ensure_visible`, `select_column`, `next_column`, `previous_column`.
- `Table`: `with_header`, `with_footer`, `render`.
- `Ratio`: `percent`, `value`.
- `Gauge`: `labeled`, `render`; `LineGauge`, `Sparkline`, `BarChart`: `render`; `BarChart` also `validate`.
- `Axis`: `validate`, `lower`, `upper`, `title`, `labels`.
- `Dataset`: `validate`, `xs`, `ys`, `name`, `kind`, `marker`, `style`.
- `Chart`: `datasets`, `x_axis`, `y_axis`, `render`.
- `Tabs`: `render`.
- `ScrollbarState`: `maximum_position`, `normalize`, `next`, `previous`.
- `ScrollbarSymbols`: `vertical`, `horizontal`.
- `Scrollbar`: `horizontal`, `render`.

## Source map

- [Basic widgets](https://github.com/zharia/mojotui/blob/main/mojotui/widgets/basic.mojo)
- [Collection widgets](https://github.com/zharia/mojotui/blob/main/mojotui/widgets/collection.mojo)
- [Data widgets](https://github.com/zharia/mojotui/blob/main/mojotui/widgets/data.mojo)
- [Charts](https://github.com/zharia/mojotui/blob/main/mojotui/widgets/chart.mojo)
- [Navigation widgets](https://github.com/zharia/mojotui/blob/main/mojotui/widgets/navigation.mojo)
- [Core widget contract](core)
