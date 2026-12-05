# Text and Unicode

Terminal text is not a simple mapping from bytes to columns. UTF-8 code units, Unicode scalar values, grapheme clusters and terminal cell widths are different concepts.

## Grapheme-aware behaviour

Editing and rendering operate on extended grapheme clusters. A visible symbol may contain multiple Unicode code points, and some graphemes occupy two terminal cells.

## Cell width

Rendered grapheme width is constrained to zero, one or two terminal cells. Wide-cell continuation state is represented explicitly so clipping and replacement do not corrupt adjacent cells.

## Versioned width data

The project delegates terminal-width data to its versioned Moji dependency. Conformance fixtures cover combining marks, CJK, emoji, ZWJ sequences, flags, variation selectors, tabs, controls and malformed input.

## Complexity matters

Grapheme iteration should be linear. Repeated indexed rescans through a string are inappropriate in hot rendering and editing paths.

[Known limitations](https://github.com/zharia/mojotui/blob/main/docs/limitations.md)
