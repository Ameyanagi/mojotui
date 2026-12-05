# Themes and colour

MojoTUI separates semantic theme intent from the resolved colour stored in a rendered cell.

## Adaptive colour

`AdaptiveColor` selects a light, dark or unknown-appearance alternative. `ProfiledColor` describes fallbacks for monochrome, ANSI-16, ANSI-256 and truecolor output.

Resolution happens before a colour is written into a cell. The buffer and frame diff therefore contain ordinary resolved colour values, not unresolved theme expressions.

## Deterministic resolution

Colour resolution is a pure operation over an explicit `TerminalCapabilities` value. Rendering does not query the terminal or inspect ambient state.

## Capability precedence

The design prefers an explicit application override, then conservative detection and environment hints, followed by a documented fallback. Headless tests should pass capabilities explicitly when exercising a particular appearance or colour profile.

[Backends and capabilities](/mojotui/reference/backends)
