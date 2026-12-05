# Examples

The repository examples are executable demonstrations of MojoTUI's layers.

| Example | Demonstrates | Command |
| --- | --- | --- |
| Hello | Buffer and pure widget rendering | `pixi run mojo run -I . examples/hello.mojo` |
| Counter | Typed application host and convenience runner | `pixi run counter` |
| Dashboard | Interactive system-monitor-style application | `pixi run dashboard` |
| Editor | Document editing, selection, history and file operations | `pixi run editor -- notes.txt` |
| Fuzzy picker | Focused query editing and selection | `pixi run fuzzy` |
| Form | Focus traversal, validation, submit and cancel | `pixi run form` |
| Virtual list | Lazy navigation through 50,000 logical rows | `pixi run virtual-list` |

## Suggested tour

1. Run `hello` to understand buffer rendering.
2. Run `counter` to see the application host.
3. Run `dashboard` to see widgets and state working together.
4. Run `virtual-list` to inspect viewport-aware rendering.
5. Run `editor` to explore the editor subsystem.

The [README](https://github.com/zharia/mojotui#examples) remains the concise entry point; the source code is the definitive reference for current example APIs.
