# Forms API

The `forms` package provides editor-backed and simple terminal form controls. It is a convenience layer above the core widgets and editor engine, not a separate application-state system.

**Import:** `from mojotui.forms import ...`  
**Convenience import:** public form names are re-exported from `mojotui`.

## `TextInput`

Single-line editable text control. It is a stateful widget using `EditorState` for text, selection, cursor and history semantics. Its constructor accepts `placeholder: Line = Line()`, `focused: Bool = False`, and optional base, placeholder and cursor styles. It does not take the editable text itself: the caller supplies persistent `EditorState`. Use the static `TextInput.with_block(block, ...)` factory to add a block, then render with `render(area, buffer, state).

- `render_readonly(...)` renders a non-interactive projection.
- `execute_text_input_command(state, command)` applies a typed editor/text-input command to the supplied state.

The control does not own the application's model. The caller owns and persists `EditorState`.

## `TextArea`

Multiline editable text control, also backed by `EditorState`. Its constructor accepts `wrap_mode` (default `WrapMode.SOFT`), `tab_width` (default 4), `show_line_numbers` (default false) and `style`. It shares the editor's document, selection, movement and history semantics rather than introducing a second text-storage implementation. It supports `render` and `render_readonly`; unlike `TextInput`, it has no `with_block` factory.

Use `TextInput` for one-line entry and `TextArea` for multiline content. For full editor behaviour, use the `Editor` widget directly.

## `Checkbox`

A stateless visual checkbox. Construct with `label: Line`, optional `checked` and `focused` booleans, and base/focused styles. The application owns the authoritative boolean and maps activation input into a message that changes it.

## `Button`

Stateless button presentation. Construct with `label: Line`, optional `focused` boolean, and base/focused styles. It renders a label and visual state; it does not invoke a callback or mutate application state. The application owns activation handling and any resulting action.

## State and command flow

1. The application owns each control's state (for editable controls, `EditorState`; for a checkbox, a boolean in the application model).
2. The input layer produces typed events.
3. The application maps events into messages and updates its model/control state.
4. The view reconstructs the control value and renders it.
5. Effects such as validation, persistence or submission are represented by application commands and handled outside rendering.

This separation keeps form rendering deterministic and avoids hidden callbacks or widget-owned domain state.

## Exported helper

### `execute_text_input_command(state, command)`
Apply a typed text-input command to caller-owned `EditorState` with a caller-supplied `Clipboard` implementation. It returns `Bool` to report whether the document changed and may raise if the editing operation is invalid. Newline insertion and paste newlines are filtered to preserve the one-line invariant.

## Member index

- `TextInput`: `with_block`, `render`, `render_readonly`.
- `TextArea`: `render`, `render_readonly`.
- `Checkbox`: `render`.
- `Button`: `render`.
- Free function: `execute_text_input_command`.

## Source map

- [Form controls](https://github.com/zharia/mojotui/blob/main/mojotui/forms/controls.mojo)
- [Editor state and widget](editor)
- [Application model and effects](application)
