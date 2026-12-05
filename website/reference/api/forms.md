# Forms API

The `forms` package provides editor-backed and simple terminal form controls. It is a convenience layer above the core widgets and editor engine, not a separate application-state system.

**Import:** `from mojotui.forms import ...`  
**Convenience import:** public form names are re-exported from `mojotui`.

## `TextInput`

Single-line editable text control. It is a stateful widget using `EditorState` for text, selection, cursor and history semantics. Construct with its initial/configuration values, optionally decorate it with `with_block(block)`, and render with `render(area, buffer, state)`.

- `render_readonly(...)` renders a non-interactive projection.
- `execute_text_input_command(state, command)` applies a typed editor/text-input command to the supplied state.

The control does not own the application's model. The caller owns and persists `EditorState`.

## `TextArea`

Multiline editable text control, also backed by `EditorState`. It shares the editor's document, selection, movement and history semantics rather than introducing a second text-storage implementation. It supports `render` and `render_readonly`.

Use `TextInput` for one-line entry and `TextArea` for multiline content. For full editor behaviour, use the `Editor` widget directly.

## `Checkbox`

Stateless visual checkbox. Its checked value is supplied when constructing/rendering the widget; the application owns the actual boolean and maps activation input into an application message that changes it.

## `Button`

Stateless button presentation. It renders a label and visual state; it does not invoke a callback or mutate application state. The application owns activation handling and any resulting action.

## State and command flow

1. The application owns each control's state (for editable controls, `EditorState`; for a checkbox, a boolean in the application model).
2. The input layer produces typed events.
3. The application maps events into messages and updates its model/control state.
4. The view reconstructs the control value and renders it.
5. Effects such as validation, persistence or submission are represented by application commands and handled outside rendering.

This separation keeps form rendering deterministic and avoids hidden callbacks or widget-owned domain state.

## Exported helper

### `execute_text_input_command(state, command)`
Apply a typed text-input command to caller-owned `EditorState`. It returns the command execution outcome and may raise if the editing operation is invalid.

## Member index

- `TextInput`: `with_block`, `render`, `render_readonly`.
- `TextArea`: `with_block`, `render`, `render_readonly`.
- `Checkbox`: `render`.
- `Button`: `render`.
- Free function: `execute_text_input_command`.

## Source map

- [Form controls](https://github.com/zharia/mojotui/blob/main/mojotui/forms/controls.mojo)
- [Editor state and widget](editor)
- [Application model and effects](application)
