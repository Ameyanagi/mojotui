# Terminal sessions and backends

The terminal layer owns interaction with the user's terminal. Rendering remains backend-independent; terminal sessions and concrete backends are the boundary where operating-system and terminal-protocol behaviour enters the application.

## Session responsibilities

A terminal session coordinates raw mode, alternate-screen state, cursor visibility, bracketed paste, mouse capture and restoration. Normal return and catchable failure paths must restore terminal state as far as the operating system permits.

No framework can promise restoration after an uncatchable process kill such as SIGKILL. Applications should use structured ownership and explicit close paths rather than treating destructor cleanup as their only restoration strategy.

## Backend modes

| Backend | Intended use | I/O |
| --- | --- | --- |
| ANSI/POSIX | Full-screen interactive terminal presentation | Writes terminal control and cell output |
| Inline | Fixed-height output embedded in surrounding terminal content | Writes relative cursor movement and cell output |
| Headless | Deterministic frame inspection, snapshots and tests | No terminal I/O |

The inline backend owns a fixed-height region at the current cursor location. Its width follows observed terminal resizing, but its height does not grow dynamically. Unrelated writes to the same output descriptor while it is active invalidate its cursor anchor.

## Capability model

Backends expose configured `TerminalCapabilities`. Colour resolution consumes those values; rendering does not query terminal state. ANSI and inline backends use conservative environment hints when no explicit capability value is supplied. Headless output uses deterministic defaults.

For reproducible output, tests, remote transports or application-controlled themes, pass capabilities explicitly. See [backends and capabilities](/reference/backends) and the repository's [terminal support contract](https://github.com/zharia/mojotui/blob/main/docs/terminals.md).

## Lifecycle tests

Pseudo-terminal tests exercise startup, restoration, resize, input and failure paths. Leaving a shell in raw mode after an ordinary application failure is a serious defect. See the [testing strategy](/quality/testing) and [terminal lifecycle tests](https://github.com/zharia/mojotui/tree/main/tests).
