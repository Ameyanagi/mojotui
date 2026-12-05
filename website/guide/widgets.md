# Widgets and layout

MojoTUI's widgets are composable renderers. Stateless widgets render from value data; stateful widgets receive explicit state such as a selected row or scroll offset.

## Widget families

The current repository includes blocks and borders, paragraphs and rich text, lists and multiline tables, tabs, gauges, scrollbars, forms, editor controls, charts and lazy virtual lists.

## Layout

The layout system distributes horizontal or vertical space using fixed, minimum, maximum, percentage, ratio, fill and spacing constraints, with alignment and flex behaviour. Layout and rendering clip to the active viewport.

## Stateful behaviour

Selection, scrolling, focus and editing state belong to the application or an explicitly supplied widget-state value. Avoid hidden mutable state: it makes rendering harder to reproduce and tests harder to trust.

## Large collections

The lazy `VirtualList` renders only visible rows. Its viewport navigation can jump through large logical collections without eagerly constructing rich-text content for every row.

[Widget reference](/mojotui/reference/widgets)
