# Terminal sessions and backends

The terminal layer owns interaction with the user's terminal.

## Session responsibilities

A terminal session coordinates raw mode, alternate-screen state, cursor visibility, bracketed paste, mouse capture and restoration. Normal return and catchable failure paths must restore terminal state as far as the operating system permits.

No framework can promise restoration after an uncatchable process kill such as SIGKILL. The project does not make that claim.

## Backend modes

- **ANSI/POSIX:** interactive terminal presentation.
- **Inline:** bounded-height output integrated with surrounding terminal content.
- **Headless:** deterministic frame inspection and testing without terminal output.

## Capability model

Backends expose configured terminal capabilities. Colour resolution consumes those values; rendering does not query terminal state. Conservative fallbacks are preferable to guessing unsupported terminal features.

## Lifecycle tests

Pseudo-terminal tests exercise startup, restoration, resize, input and failure paths. Leaving a shell in raw mode after an ordinary application failure is a serious defect.

[Terminal assumptions](https://github.com/zharia/mojotui/blob/main/docs/terminals.md) · [Testing strategy](/mojotui/quality/testing)
