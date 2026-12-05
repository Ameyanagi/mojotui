# API map

This page is a navigational map of MojoTUI's public surface, not a replacement for the source-level API or compiler-checked examples. The exact exported symbols are documented in the repository's [API map](https://github.com/zharia/mojotui/blob/main/docs/api.md).

## API-by-API reference

The package reference is split by architectural layer. Each page describes the exported types and functions, their responsibilities, key methods, ownership and failure semantics, with direct links to the defining Mojo source modules.

- [Core: geometry, layout, buffers, styles and widget contracts](/reference/api/core)
- [Text: rich text and Unicode measurement](/reference/api/text)
- [Widgets: basic, collection, chart, data and navigation widgets](/reference/api/widgets)
- [Terminal: frames, backends, capabilities and sessions](/reference/api/terminal)
- [Events: input types, incremental parser and POSIX reactor](/reference/api/events)
- [Application: model, effects, adapters, queues, focus and hosts](/reference/api/application)
- [Editor: document, history, selections, commands, services and widget](/reference/api/editor)
- [Forms: text input, text area, checkbox and button](/reference/api/forms)

## Choose the layer you need

| If you need to… | Start with | Main concepts |
| --- | --- | --- |
| Draw content without opening a terminal | `mojotui.core`, `mojotui.text`, `mojotui.widgets` | `Buffer`, `Rect`, `Layout`, `Style`, `Text`, `Widget` |
| Build reusable interface elements | `mojotui.widgets` | `Block`, `Paragraph`, `List`, `Table`, `Tabs`, `Gauge`, `Chart`, `VirtualList` |
| Control terminal presentation | `mojotui.terminal` | `Terminal`, `Frame`, `FramePatch`, `AnsiBackend`, `InlineBackend`, `HeadlessBackend` |
| Receive keyboard and mouse input | `mojotui.event` | `InputParser`, `InputEvent`, `PosixReactor` |
| Own application state and transitions | `mojotui.app` | `Application`, `MessageQueue`, `ApplicationRuntime`, `ApplicationHost` |
| Execute commands and subscriptions | `mojotui.app` plus an adapter | `Command`, `Subscription`, `RuntimeAdapter`, `RuntimeScope` |
| Edit text documents | `mojotui.editor` | `Document`, `EditorEngine`, `SelectionSet`, `Editor` |
| Build text-entry forms | `mojotui.forms` | `TextInput`, `TextArea` |

The top-level `mojotui` package re-exports common public types for convenience. Subpackages provide narrower import paths. Consult the [API stability tiers](/quality/api-stability) before depending on a particular surface: core rendering and terminal APIs have a different stability designation from the application, event, editor and forms layers.

## Recommended adoption paths

### Headless renderer

Start with `Buffer`, geometry and a widget. Render into a caller-owned buffer, then inspect the cells in a test. This is the smallest dependency path and does not require terminal session management.

See [your first application](/guide/first-application), [rendering](/guide/rendering) and the [widget reference](/reference/widgets).

### Interactive terminal application

Use `TerminalApplicationHost` when you want the framework to own the POSIX terminal session, input parser, reactor and frame transactions. Keep application state in your model and return effects as typed commands. Supply a concrete `RuntimeAdapter` to execute those effects.

See the [application model](/architecture/application-model), [terminal backends](/architecture/terminal-backends) and [runtime integration](/architecture/runtime-integration).

### Editor integration

Use `Document` and `EditorEngine` independently when you need document operations without a terminal. Use `Editor` or the form controls when you need a rendered editing surface. File and clipboard services are explicit interfaces; native clipboard reads are not supplied by the OSC 52 copy provider.

See the [editor reference](/reference/editor) and the [editor model documentation](https://github.com/zharia/mojotui/blob/main/EDITOR.md).

## Source of truth

- [Complete exported API map](https://github.com/zharia/mojotui/blob/main/docs/api.md)
- [Architecture and package direction](https://github.com/zharia/mojotui/blob/main/ARCHITECTURE.md)
- [API stability policy](https://github.com/zharia/mojotui/blob/main/docs/stability.md)
- [Pre-1.0 migration notes](https://github.com/zharia/mojotui/blob/main/docs/migration.md)

The source and tests remain authoritative where a prose example and the current compiler disagree. MojoTUI is experimental; verify imports against the exact compiler version pinned by the checkout.
