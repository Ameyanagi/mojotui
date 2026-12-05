"""Repeated large-document edit, history, and viewport benchmarks."""

from std.benchmark import keep
from std.collections import List as MojoList
from std.time import perf_counter_ns

from mojotui import (
    Buffer,
    Editor,
    EditorEngine,
    EditorState,
    Rect,
    Selection,
    SelectionSet,
)

comptime TARGET_BYTES = 10 * 1024 * 1024
comptime EDIT_PAIRS = 1_000
comptime HISTORY_PAIRS = 1_000
comptime VIEWPORTS = 500
comptime WARMUP_SAMPLES = 3
comptime SAMPLES = 15


def _sort_timings(mut values: MojoList[Int]):
    for index in range(1, len(values)):
        var value = values[index]
        var destination = index
        while destination > 0 and values[destination - 1] > value:
            values[destination] = values[destination - 1]
            destination -= 1
        values[destination] = value


def large_ascii_document() -> String:
    var text = String()
    var line = String(
        "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdef\n"
    )
    while text.byte_length() < TARGET_BYTES:
        text += line
    return text^


def _edit_sample(source: String) raises -> Int:
    var editor = EditorEngine(
        source.copy(), max_transactions=3000, max_history_bytes=128 * 1024 * 1024
    )
    var middle = editor.document.byte_length() // 2
    var started = perf_counter_ns()
    for _ in range(EDIT_PAIRS):
        _ = editor.insert(middle, "x")
        _ = editor.delete(middle, middle + 1)
    var elapsed = perf_counter_ns() - started
    keep(editor.document.byte_length())
    return elapsed // (EDIT_PAIRS * 2)


def _history_sample(source: String) raises -> Int:
    var editor = EditorEngine(
        source.copy(), max_transactions=3000, max_history_bytes=128 * 1024 * 1024
    )
    var middle = editor.document.byte_length() // 2
    # Populate history outside the timed region so each sample starts from the
    # same transaction depth and document shape.
    for _ in range(HISTORY_PAIRS):
        _ = editor.insert(middle, "x")
        _ = editor.delete(middle, middle + 1)
    var started = perf_counter_ns()
    for _ in range(500):
        _ = editor.undo()
    for _ in range(500):
        _ = editor.redo()
    var elapsed = perf_counter_ns() - started
    keep(editor.document.version)
    return elapsed // 1_000


def _viewport_sample(source: String) raises -> Int:
    var state = EditorState(source.copy())
    var widget = Editor(show_line_numbers=True)
    var started = perf_counter_ns()
    for index in range(VIEWPORTS):
        var line = (index * 251) % state.engine.document.line_count()
        var offset = state.engine.document.line_start(line)
        state.engine.selections = SelectionSet([Selection.caret(offset)])
        state.top_line = line
        var buffer = Buffer(Rect(0, 0, 80, 24))
        var area = buffer.area.copy()
        widget.render(area, buffer, state)
        keep(buffer)
    var elapsed = perf_counter_ns() - started
    return elapsed // VIEWPORTS


def _report(label: String, values: MojoList[Int], divisor: Float64):
    print(
        label,
        " p50 (us): ",
        Float64(values[len(values) // 2]) / divisor,
        " p95 (us): ",
        Float64(values[len(values) - 1]) / divisor,
        sep="",
    )


def main() raises:
    var source = large_ascii_document()
    var edit_timings = MojoList[Int](capacity=SAMPLES)
    var history_timings = MojoList[Int](capacity=SAMPLES)
    var viewport_timings = MojoList[Int](capacity=SAMPLES)

    for _ in range(WARMUP_SAMPLES):
        _ = _edit_sample(source)
        _ = _history_sample(source)
        _ = _viewport_sample(source)

    for _ in range(SAMPLES):
        edit_timings.append(_edit_sample(source))
        history_timings.append(_history_sample(source))
        viewport_timings.append(_viewport_sample(source))

    _sort_timings(edit_timings)
    _sort_timings(history_timings)
    _sort_timings(viewport_timings)

    print("document bytes:", source.byte_length())
    print("edit operations per sample:", EDIT_PAIRS * 2)
    print("history operations per sample:", 1_000)
    print("viewports per sample:", VIEWPORTS)
    print("warmup samples:", WARMUP_SAMPLES)
    print("measured samples:", SAMPLES)
    _report("middle edit", edit_timings, 1_000.0)
    _report("history operation", history_timings, 1_000.0)
    _report("editor viewport", viewport_timings, 1_000.0)
