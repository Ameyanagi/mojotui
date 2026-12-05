# Layout and styling

## Layout constraints

The layout engine supports horizontal and vertical distribution with fixed, minimum, maximum, percentage, ratio, fill and spacing constraints, together with alignment and flex distribution.

Shared Ratatui constraint names are tested against behavioural fixtures where compatibility is intended. MojoTUI does not promise source compatibility with Ratatui.

## Style composition

Styles use composable patches. A widget can add or override selected attributes without discarding inherited style information.

## Colour profiles

Resolved colours support monochrome, ANSI-16, ANSI-256 and truecolor output. Adaptive colour chooses light or dark alternatives before profile fallback is applied.

## Determinism

Layout and colour resolution should depend on explicit inputs. Rendering must not query the terminal or ambient environment while drawing.

[Themes and colour](/mojotui/guide/themes) · [Backends](/mojotui/reference/backends)
