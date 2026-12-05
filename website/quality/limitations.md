# Known limitations

MojoTUI is experimental and pre-1.0. Its public APIs may change, and its supported compiler is pinned to an exact stable Mojo release.

## Platform and terminal

- Windows is not supported; the current platform boundary uses POSIX descriptors, termios, polling and ioctl.
- The input parser covers common ANSI, SGR mouse, focus and bracketed-paste sequences. It does not negotiate every terminal keyboard protocol.
- Automatic colour detection is deliberately conservative. It uses process-environment hints and does not query the terminal background with OSC 11.
- A terminal cannot be restored after an uncatchable process kill such as SIGKILL.
- Inline output owns a fixed-height region. Unrelated writes to the same descriptor while it is active invalidate its cursor anchor.

## Text, editor and clipboard

- Terminal width is based on the project's pinned Unicode width data. A terminal configured with different emoji or ambiguous-width behaviour can disagree with the renderer.
- The editor accepts UTF-8 and preserves a BOM plus LF or CRLF line endings; other encodings require an application adapter.
- Syntax highlighting is an integration interface with stale-result protection; MojoTUI does not ship a grammar collection or parser.
- OSC 52 supports bounded clipboard copy. Native clipboard reads and external clipboard-change tracking require a host-provided `Clipboard` implementation.
- Undo history is in-memory and is not persisted across editor sessions.

## Scope and maturity

- The application host, event, editor and form surfaces remain experimental even though they are statically typed and tested.
- The runtime adapter is a runtime-neutral contract; the project does not depend on private, unfinished Mojo AsyncRT internals or provide a general-purpose executor.
- Canvas-style arbitrary drawing and a general-purpose constraint solver are not part of the current widget/layout contract.
- Ratatui is a behavioural reference for selected concepts, not a source-compatibility target.

The canonical limitation register is [docs/limitations.md](https://github.com/zharia/mojotui/blob/main/docs/limitations.md). See also [terminal assumptions](https://github.com/zharia/mojotui/blob/main/docs/terminals.md) and the [API stability policy](https://github.com/zharia/mojotui/blob/main/docs/stability.md).
