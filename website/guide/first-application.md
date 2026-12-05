# Your first application

MojoTUI supports two useful starting points: render a widget into a buffer, or build an interactive application around a typed model.

## Begin with pure rendering

A widget can render into a caller-owned buffer without opening a terminal:

```mojo
from mojotui import Buffer, Line, Paragraph, Rect, Text

def main() raises:
    var area = Rect(0, 0, 24, 3)
    var frame = Buffer(area)
    var message = Paragraph(
        Text.from_line(Line.from_text("hello from Mojo"))
    )
    message.render(area, frame)
    print("Rendered a frame.")
```

This path is useful for small utilities, snapshots and tests.

## Move to an interactive host

For interactive applications, implement the `Application` contract and run it under `TerminalApplicationHost`.

The conceptual loop is:

1. **Initialise** a model and any startup commands.
2. **Receive** a concrete message from input or an effect adapter.
3. **Update** the model and return commands.
4. **Render** the current model through a deterministic view.
5. **Interpret** commands outside the state transition and deliver results as messages.

The application owns its domain state. Widgets receive the state they need; they do not become hidden state containers.

See the [counter example](https://github.com/zharia/mojotui/blob/main/examples/counter.mojo), [dashboard](https://github.com/zharia/mojotui/blob/main/examples/dashboard.mojo) and [application model](/mojotui/architecture/application-model).

## Keep the first increment small

Start with one screen, one model and a small message type. Add subscriptions and effects only when the application needs them. The framework is designed to support larger systems, but it should not force their complexity into a small tool.
