# Editor API

The `editor` package separates document editing semantics from the terminal widget that presents them. Documents and edit operations can be used independently of a terminal session. The editor widget is one projection of that state.

**Import:** `from mojotui.editor import ...`  
**Convenience import:** public editor names are re-exported from `mojotui`.

## Document model

### `Document`
Move-owned UTF-8 text document backed by a piece-table/treap representation. Construct with initial text or an empty string.

| Method | Contract |
|---|---|
| `revision()` | Return the document revision token |
| `byte_length()` | UTF-8 byte length |
| `newline_count()`, `line_count()` | Logical line counts |
| `piece_count()`, `tree_height()` | Structural diagnostics |
| `is_utf8_boundary(offset)` | Check whether an offset is a valid UTF-8 boundary |
| `insert(offset, text)` | Insert UTF-8 text; validates boundary and range |
| `delete(start, end)` | Delete a byte range and return deleted text |
| `replace(start, end, text)` | Replace a byte range and return prior content |
| `to_string()`, `slice(start, end)` | Materialize all or part of the text |
| `line_of_offset(offset)` | Resolve an offset to a logical line |
| `line_start(line)`, `line_end(line)`, `line_text(line)` | Inspect line boundaries/content |
| `position_at(offset)`, `offset_at(line, byte_column)` | Convert between byte offset and line/byte-column |
| `create_marker(offset, affinity)` | Create a tracked logical position |
| `marker_offset(id)`, `remove_marker(id)` | Resolve or remove a marker |
| `active_marker_count()` | Count live markers |
| `validate()` | Validate internal document structure |

Offsets and columns are UTF-8 byte offsets, not grapheme indices or terminal columns. Use the selection/measurement helpers when user-perceived characters or display columns are required. Mutations require valid UTF-8 boundaries and may raise.

### `DocumentRevision`
Opaque comparable revision token used to identify a document state. Compare revisions; do not infer meaning from internal representation.

### `PieceSource`
Nominal source selector for original/additional document storage.

### `MarkerAffinity`
Nominal marker bias controlling how a marker behaves when text is inserted at its exact offset.

### `MarkerId`
Opaque identifier returned by marker creation.

### `TextPosition`
Position value containing byte offset, logical line and byte column. It does not mean terminal display column.

## Editing and history

### `Edit`
One edit request with start/end byte offsets and replacement text. It is the unit consumed by batch edit application.

### `EditorEngine`
Owns a `Document`, selection state and bounded undo/redo history. Its API includes:

- `apply(edits)` — validate and apply a set of edits as one transaction.
- `insert(offset, text)`, `delete(start, end)`, `replace(start, end, text)`.
- `can_undo()`, `can_redo()`.
- `undo()`, `redo()`.
- `clear_history()`.

Edits are validated before mutation. History checks the expected document state; stale history is rejected rather than applied to a divergent document. Batch edits are applied transactionally and report whether content changed.

## Selections and cursor movement

### `Selection`
One anchor/caret range. `Selection.caret(offset)` creates an empty caret; `start()`, `end()` and `is_empty()` expose the normalized range.

### `SelectionSet`
A set of selections with a primary selection. `primary_selection()` returns the primary range; `normalize(document)` clamps/validates positions against a document.

### `CursorMotion`
Cursor offset plus optional desired display column used to preserve horizontal intent during vertical movement.

### `next_grapheme_offset(document, offset)` / `previous_grapheme_offset(document, offset)`
Move by one user-perceived grapheme boundary.

### `display_column(document, offset, ...)`
Resolve a byte offset to terminal display column, accounting for grapheme widths and configured ambiguous-width policy.

### `offset_for_display_column(document, line, column, ...)`
Resolve a target display column on a line to a safe byte offset.

### Movement helpers
`move_vertical`, `move_selection_left`, `move_selection_right` and `move_selection_vertical` transform cursor/selection state while respecting document boundaries and grapheme movement.

## Editor commands and controllers

### `EditorCommandKind`
Nominal command selector for editing and navigation actions.

### `EditorCommand`
Typed command value. `EditorCommand.insert(text)` creates insertion; `EditorCommand.motion(kind, extend=False)` creates a cursor motion command. Additional command variants are represented by the named command kinds.

### `execute_editor_command(engine, command)`
Apply a command to an `EditorEngine`, including selection replacement and deletion operations. It may raise for invalid document operations.

### `selected_text(engine)`
Return the text selected by the engine's current selection set.

### `ControllerActionKind` and `EditorControllerAction`
Typed result values used by key controllers. `EditorControllerAction.edit(command)` wraps an editor command.

### Keymap factories
- `default_editor_keymap()`
- `emacs_editor_keymap()`
- `vim_normal_keymap()`
- `vim_insert_keymap()`

Each returns a typed `Keymap[EditorControllerAction]` for its respective interaction convention.

### `text_input_action(...)` and `terminal_text_input_command(...)`
Translate key input into editor/controller actions or terminal text-input commands. These are adapters between key events and editing semantics; they do not themselves own the terminal session.

## Highlighting

### `HighlightRange`
Document byte range with a resolved `Style`.

### `HighlightRequest`
Request tied to a document version and byte range. Version association lets the consumer reject stale highlighting output.

### `HighlightSnapshot`
Immutable result containing the versioned highlight data returned by a highlighter.

### `HighlightState`
Tracks current request/results. `request(...)` records desired work; `apply(document, snapshot)` accepts only a snapshot compatible with the current document; `style_for(...)` resolves style for a byte position/range.

Highlight computation can happen outside the editor. Results return as snapshots and must be checked against document version before application.

## File service

### `LineEnding`
Nominal line-ending policy used when serializing text.

### `FileMetadata`
Filesystem identity and change metadata (device, inode, size and modification time). `equals(other)` compares metadata.

### `LoadedFile`
Loaded text plus metadata/line-ending information needed for safe save workflows.

### `SaveOptions`
Serialization and save policy, including line-ending/BOM behaviour where configured.

### `LocalFileService`
Local filesystem service:

- `metadata(path)` — inspect file metadata.
- `load(path)` — read text and metadata into `LoadedFile`.
- `has_external_change(...)` — compare the current file with previously observed metadata.
- `serialize(content, options)` — produce bytes/text according to save policy.
- `save_atomic(...)` — write through an atomic replacement path.

The service is POSIX-oriented. The editor model itself does not perform filesystem I/O; applications decide when to call the service and how to report results.

## Clipboard

### `Clipboard`
Trait with `read()` and `write(text)` operations. Implementations may raise when the provider is unavailable or rejects the operation.

### `MemoryClipboard`
In-memory clipboard for tests and non-system workflows. Construct with optional initial content.

### `Osc52Clipboard`
Terminal OSC 52 clipboard writer/reader abstraction. OSC 52 support varies by terminal and multiplexers. The provider's `read()` returns only the last value written through that same provider; it cannot synchronously read the external system clipboard. Writes are bounded by the configured maximum payload.

### `encode_base64(text)`
Encode text for OSC 52 transport.

### `osc52_copy_sequence(text, max_bytes=100_000)`
Build a bounded OSC 52 copy sequence. Oversized payloads are rejected.

### `clipboard_round_trip(clipboard, ...)`
Generic helper exercising a clipboard implementation's read/write contract.

## Editor widget

### `WrapMode`
Validated editor line-wrapping policy.

### `EditorState`
Move-owned state for the interactive editor widget. Construct with initial text or an empty document. `scroll_lines(delta)` adjusts viewport scroll. The state owns editor/document interaction data; the widget value does not.

### `Editor`
Stateful editor widget. Its constructor accepts `wrap_mode` (default `WrapMode.NONE`), `tab_width` (4), `show_line_numbers` (false), `ambiguous_is_wide` (false), and base, selection, cursor and line-number styles. `Editor.with_block(block, ...)` is the static block-decorated factory. `render(area, buffer, state)` draws the editable viewport and may raise; `render_readonly(...)` draws a read-only projection.

The widget handles visible line rendering, line-number gutter, cursor visibility, selection styling and wrapping. The document and engine remain usable without this widget.

## Important coordinate distinction

| Coordinate | Unit | Used by |
|---|---|---|
| Document offset | UTF-8 byte | Document mutation, markers, edit ranges |
| Line/byte column | UTF-8 byte | Document position mapping |
| Grapheme boundary | User-perceived character | Cursor left/right movement |
| Display column | Terminal cells | Vertical movement, viewport and visual alignment |

Never pass a terminal display column where an API expects a UTF-8 byte offset.

## Exported helper functions

- `default_editor_keymap()`
- `emacs_editor_keymap()`
- `vim_normal_keymap()`
- `vim_insert_keymap()`
- `display_column(document, offset, ...)`
- `offset_for_display_column(document, line, column, ...)`
- `next_grapheme_offset(document, offset)`
- `previous_grapheme_offset(document, offset)`
- `move_vertical(...)`
- `move_selection_left(...)`
- `move_selection_right(...)`
- `move_selection_vertical(...)`
- `execute_editor_command(...)`
- `selected_text(engine)`
- `text_input_action(...)`
- `terminal_text_input_command(...)`
- `clipboard_round_trip(...)`
- `encode_base64(text)`
- `osc52_copy_sequence(text, max_bytes=100_000)`

## Member index

- `Document`: `revision`, `byte_length`, `newline_count`, `line_count`, `piece_count`, `is_utf8_boundary`, `insert`, `to_string`, `slice`, `delete`, `replace`, `create_marker`, `marker_offset`, `remove_marker`, `active_marker_count`, `line_of_offset`, `line_start`, `line_end`, `line_text`, `position_at`, `offset_at`, `tree_height`, `validate`.
- `DocumentRevision`: equality comparison.
- `EditorEngine`: `apply`, `insert`, `delete`, `replace`, `can_undo`, `can_redo`, `undo`, `redo`, `clear_history`.
- `Selection`: `caret`, `start`, `end`, `is_empty`; `SelectionSet`: `primary_selection`, `normalize`.
- `CursorMotion`: carries target offset and optional desired display column.
- `HighlightState`: `request`, `apply`, `style_for`.
- `FileMetadata`: `equals`; `LocalFileService`: `metadata`, `load`, `has_external_change`, `serialize`, `save_atomic`.
- `Clipboard`: `read`, `write`; `MemoryClipboard` and `Osc52Clipboard` implement this contract.
- `EditorCommand`: `insert`, `motion`; `EditorControllerAction`: `edit`.
- `EditorState`: `scroll_lines`; `Editor`: `with_block`, `render`, `render_readonly`.
- Helper functions: `next_grapheme_offset`, `previous_grapheme_offset`, `display_column`, `offset_for_display_column`, `move_vertical`, `move_selection_left`, `move_selection_right`, `move_selection_vertical`, `selected_text`, `execute_editor_command`, `default_editor_keymap`, `emacs_editor_keymap`, `vim_normal_keymap`, `vim_insert_keymap`, `text_input_action`, `terminal_text_input_command`, `encode_base64`, `osc52_copy_sequence`, `clipboard_round_trip`.

## Source map

- [Document](https://github.com/zharia/mojotui/blob/main/mojotui/editor/document.mojo)
- [History and edit engine](https://github.com/zharia/mojotui/blob/main/mojotui/editor/history.mojo)
- [Selections and movement](https://github.com/zharia/mojotui/blob/main/mojotui/editor/selection.mojo)
- [Commands](https://github.com/zharia/mojotui/blob/main/mojotui/editor/commands.mojo) · [Controllers](https://github.com/zharia/mojotui/blob/main/mojotui/editor/controllers.mojo)
- [Highlighting](https://github.com/zharia/mojotui/blob/main/mojotui/editor/highlight.mojo)
- [File service](https://github.com/zharia/mojotui/blob/main/mojotui/editor/file_service.mojo)
- [Clipboard](https://github.com/zharia/mojotui/blob/main/mojotui/editor/clipboard.mojo)
- [Editor widget](https://github.com/zharia/mojotui/blob/main/mojotui/editor/widget.mojo)
