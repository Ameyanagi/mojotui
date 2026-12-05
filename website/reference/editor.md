# Editor engine

MojoTUI includes an editor subsystem designed to be more than a single-line input widget.

## Capabilities

The repository includes a piece-table document model, selections, multi-selection undo/redo, editing transactions, file services, controller integration points, highlighting hooks and an editor widget.

## Application integration

The editor is driven by explicit application messages and effects. File loading and saving are represented through typed operations; the view renders read-only state without mutating the document.

## Large documents

The design aims to avoid whole-document work for every keystroke and to keep viewport navigation responsive on large UTF-8 files. Performance claims must be tied to checked-in benchmarks and current test evidence.

## Example

```sh
pixi run editor -- notes.txt
```

[Editor model](https://github.com/zharia/mojotui/blob/main/EDITOR.md) · [Interactive editor guide](https://github.com/zharia/mojotui/blob/main/docs/editor-example.md)
