# Text API

The `text` package provides Unicode-aware measurement and rich-text values. It separates logical text from terminal-cell storage: text values describe content; widgets and buffers decide how that content is laid out and presented.

**Import:** `from mojotui.text import ...`  
**Convenience import:** all public names are re-exported from `mojotui`.

## Public types

### `Alignment`
Validated nominal alignment value used by `Line`, `Text` and paragraph rendering. Use its named constants (start, centre, end) rather than raw integers.

### `Span`
A grapheme-aware text segment with a `StylePatch`. Constructors:

- `Span.raw(content)` — unstyled content.
- `Span.styled(content, style)` — content with a resolved style converted to a patch.
- `Span.patched(content, patch)` — content with compositional styling.

Methods: `width(ambiguous_is_wide=False)`, `resolved_style(base)`, `write(point, ...)`, `render(area, buffer)`, `apply_style_patch(patch)`, `patched_style(patch)`. Chainable style helpers are `bold`, `italic`, `dim`, `underlined`, `reversed`, `crossed_out`, `fg` and `bg`.

### `Line`
An ordered collection of spans with alignment. Construct from text or spans using `Line.from_text`, `Line.raw` or `Line.styled`; `Line.highlighted` constructs a highlighted line. Methods include:

- `width(ambiguous_is_wide=False)` — terminal display width.
- `append(span)` — append a span.
- `set_alignment(alignment)` / `aligned(alignment)`.
- `write(point, ...)` and `render(area, buffer)`.
- `wrapped(maximum_width, ...)` / `wrapped_words(maximum_width, ...)`.
- `scrolled(columns, ambiguous_is_wide=False)`.
- `apply_style_patch`, `patched_style` and the same chainable style helpers as `Span`.

Wrapping preserves span styling. A grapheme wider than the target width is retained as a logical line and clipped during rendering; it is never split into invalid half-cells.

### `Text`
A sequence of logical `Line` values. Construct with `Text.from_line`, `Text.from_text`, `Text.raw` or `Text.styled`. Newline-delimited input is split into logical lines.

Methods: `height()`, `width(ambiguous_is_wide=False)`, `append(line)`, `set_alignment` / `aligned`, `apply_style_patch`, `patched_style`, and `render(area, buffer)`. Rendering draws logical lines without implicit wrapping; use `Paragraph` when wrapping is required.

## Measurement functions

### `unicode_version()`
Returns the Unicode data version used by the width implementation.

### `codepoint_width(value, ambiguous_is_wide=False)`
Returns the terminal width of one Unicode code point. This is a low-level primitive; a code point is not necessarily a complete user-perceived character.

### `grapheme_width(grapheme, ambiguous_is_wide=False)`
Returns the terminal-cell width of a grapheme cluster.

### `text_width(text, ambiguous_is_wide=False)`
Returns terminal display width for a string slice, accounting for grapheme behaviour.

The optional `ambiguous_is_wide` policy controls characters whose width is context-dependent in terminal environments. Use a consistent policy throughout measurement and rendering.

## Rendering functions

### `render_line(line, area, buffer, ...)`
Render a `Line` into a caller-owned buffer within a rectangle.

### `render_text(text, area, buffer, ...)`
Render logical lines from `Text` into a caller-owned buffer. It does not perform paragraph-style wrapping.

All three rich-text values (`Span`, `Line`, `Text`) implement the core `Widget` contract and can be passed to `render_widget`.

## Styling semantics

Rich-text spans store `StylePatch`, not a fully resolved `Style`. This allows a paragraph or block base style, a span foreground and a selection modifier to compose without one erasing the others. Use `resolved_style(base)` when concrete appearance is required.

## Exported free functions

- `unicode_version()`
- `codepoint_width(value, ambiguous_is_wide=False)`
- `grapheme_width(grapheme, ambiguous_is_wide=False)`
- `text_width(text, ambiguous_is_wide=False)`
- `render_line(line, area, buffer, ...)`
- `render_text(text, area, buffer, ...)`

## Width implementation and compatibility

The public `mojotui.text` width functions are compatibility exports backed by the lower-level `mojotui.core.unicode` implementation. This keeps the dependency graph acyclic: `core` owns the width primitive used by `Cell`, while rich text in `text` builds on core.

## Member index

- `Span`: `raw`, `styled`, `patched`, `width`, `resolved_style`, `render`, `write`, `apply_style_patch`, `patched_style`, `bold`, `italic`, `dim`, `underlined`, `reversed`, `crossed_out`, `fg`, `bg`.
- `Line`: `from_text`, `highlighted`, `raw`, `styled`, `width`, `append`, `set_alignment`, `aligned`, `write`, `render`, `wrapped`, `wrapped_words`, `scrolled`, `apply_style_patch`, `patched_style`, and the style helpers listed for `Span`.
- `Text`: `from_line`, `from_text`, `raw`, `styled`, `height`, `width`, `append`, `set_alignment`, `aligned`, `apply_style_patch`, `patched_style`, `render`.
- Free functions: `unicode_version`, `codepoint_width`, `grapheme_width`, `text_width`, `render_line`, `render_text`.

## Source map

- [Rich text values and rendering](https://github.com/zharia/mojotui/blob/main/mojotui/text/rich.mojo)
- [Unicode width implementation](https://github.com/zharia/mojotui/blob/main/mojotui/text/width.mojo)
- [Core style contract](core)
