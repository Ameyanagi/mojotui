# Widget reference

This page describes widget families represented in the repository. Exact signatures are defined by current Mojo source and examples.

| Family | Purpose |
| --- | --- |
| Block | Borders, titles and grouped content |
| Paragraph | Wrapped and scrolled text |
| Rich text | Styled spans and line composition |
| List | Single- and multi-line item presentation |
| Table | Multiline tabular data and selection |
| Tabs | Navigation and active-section indication |
| Gauge | Progress and ratio display |
| Scrollbar | Viewport position and navigation |
| Form controls | Inputs, toggles, focus, validation and submission |
| Bar chart and chart | Basic data visualisation |
| VirtualList | Lazy rendering for large logical collections |
| Editor | Document editing, selections and history |

## Stateless and stateful widgets

Stateless widgets render from value data. Stateful widgets receive explicit state, such as a selected index or scroll position. State should remain visible to the application.

## Extension model

Custom widgets render immediately into a borrowed frame using the framework's widget contracts. They should respect the inherited clipping region and avoid terminal I/O.

[Custom widget guide](https://github.com/zharia/mojotui/blob/main/docs/custom-widgets.md)
