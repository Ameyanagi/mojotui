# Backends and capabilities

Backends present resolved frame changes to an output destination. The renderer remains independent of the concrete terminal.

| Backend | Intended use |
| --- | --- |
| ANSI/POSIX | Full-screen interactive terminal applications |
| Inline | Fixed-height terminal regions embedded in command output |
| Headless | Tests, snapshots and deterministic rendering |

## Capabilities

A backend exposes a configured `TerminalCapabilities` value describing relevant output properties, including colour profile. Adaptive theme resolution consumes this value before writing cells.

## Conservative detection

Capability precedence is explicit application override, safe detection, environment hints and documented fallback. Unknown terminal behaviour should not be treated as support.

## Platform boundary

OS-specific calls and FFI remain in private platform modules with documented invariants.

[Terminal assumptions](https://github.com/zharia/mojotui/blob/main/docs/terminals.md)
