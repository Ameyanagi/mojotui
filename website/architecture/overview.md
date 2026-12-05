# Architecture overview

MojoTUI is layered so the rendering core can be used without the interactive application framework.

| Layer | Responsibility |
| --- | --- |
| Core | Geometry, styles, cells, buffers, layout and frame diffs |
| Text | Graphemes, terminal width, wrapping and rich text |
| Widgets | Stateless and explicitly stateful renderers |
| Terminal | Session lifecycle, backends, capabilities and presentation |
| Event | Incremental input parsing and event delivery |
| Application | Model, messages, update/view, commands, subscriptions and focus |
| Editor | Document model, selection, transactions, history and editor widget |
| Platform | Small private boundary for OS-specific and FFI operations |

## Dependency direction

Higher-level application features depend on lower-level rendering and text primitives. The core does not depend on the application host. A consumer can use a buffer and widgets without adopting the interactive framework.

## Data flow

```text
terminal bytes -> parser -> typed events -> application messages
                                      -> update(model, message)
                                      -> commands / subscriptions
                                      -> adapters -> new messages

model -> view -> frame -> diff -> terminal backend
```

## Architectural constraints

- Rendering remains deterministic and effect-free.
- Terminal I/O stays outside the core renderer.
- Application state remains outside widgets.
- Static generics are preferred to dynamic widget erasure.
- Unsafe and FFI calls stay within the audited platform boundary.
- The framework coordinates application work but does not become a general executor.

[Source architecture](https://github.com/zharia/mojotui/blob/main/ARCHITECTURE.md)
