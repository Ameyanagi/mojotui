"""Repeated viewport-jump benchmarks for large uniform lists and tables."""

from std.benchmark import keep
from std.collections import List as MojoList
from std.time import perf_counter_ns

from mojotui import (
    Buffer,
    Constraint,
    Line,
    List,
    ListItem,
    ListState,
    Rect,
    Row,
    Table,
    TableState,
)

comptime ROW_COUNT = 50_000
comptime ITERATIONS = 500
comptime WARMUP_SAMPLES = 5
comptime SAMPLES = 101


def _sort_timings(mut values: MojoList[Int]):
    for index in range(1, len(values)):
        var value = values[index]
        var destination = index
        while destination > 0 and values[destination - 1] > value:
            values[destination] = values[destination - 1]
            destination -= 1
        values[destination] = value


def _list_sample(
    widget: List,
    mut state: ListState,
    mut buffer: Buffer,
    sample_index: Int,
) -> Int:
    var area = buffer.area.copy()
    var started = perf_counter_ns()
    for index in range(ITERATIONS):
        state.selected = UInt(
            ((sample_index * ITERATIONS + index) * 49_979) % ROW_COUNT
        )
        state.offset = 0
        widget.render(area, buffer, state)
    var elapsed = perf_counter_ns() - started
    keep(state.offset)
    keep(buffer)
    return elapsed // ITERATIONS


def _table_sample(
    widget: Table,
    mut state: TableState,
    mut buffer: Buffer,
    sample_index: Int,
) raises -> Int:
    var area = buffer.area.copy()
    var started = perf_counter_ns()
    for index in range(ITERATIONS):
        state.selected = UInt(
            ((sample_index * ITERATIONS + index) * 49_979) % ROW_COUNT
        )
        state.offset = 0
        widget.render(area, buffer, state)
    var elapsed = perf_counter_ns() - started
    keep(state.offset)
    keep(buffer)
    return elapsed // ITERATIONS


def main() raises:
    var items = MojoList[ListItem](capacity=ROW_COUNT)
    var rows = MojoList[Row](capacity=ROW_COUNT)
    for _ in range(ROW_COUNT):
        items.append(ListItem.from_text("item"))
        rows.append(Row.from_lines([Line.from_text("row")]))

    var list_widget = List(items^)
    var list_state = ListState()
    var list_buffer = Buffer(Rect(0, 0, 80, 24))
    var table_widget = Table(rows^, [Constraint.fill()])
    var table_state = TableState()
    var table_buffer = Buffer(Rect(0, 0, 80, 24))

    # Warm both paths before collecting independent sample means.
    for index in range(WARMUP_SAMPLES):
        _ = _list_sample(list_widget, list_state, list_buffer, index + SAMPLES)
        _ = _table_sample(table_widget, table_state, table_buffer, index + SAMPLES)

    var list_timings = MojoList[Int](capacity=SAMPLES)
    var table_timings = MojoList[Int](capacity=SAMPLES)
    for index in range(SAMPLES):
        list_timings.append(_list_sample(list_widget, list_state, list_buffer, index))
        table_timings.append(
            _table_sample(table_widget, table_state, table_buffer, index)
        )
    # Preserve acquisition order in the artifact. This makes drift, warmup
    # residue, and transient runner contention visible instead of hiding them
    # behind the sorted percentile summary.
    print("list viewport samples (us), acquisition order:")
    for index in range(SAMPLES):
        print(index, Float64(list_timings[index]) / 1_000.0)
    print("table viewport samples (us), acquisition order:")
    for index in range(SAMPLES):
        print(index, Float64(table_timings[index]) / 1_000.0)

    _sort_timings(list_timings)
    _sort_timings(table_timings)

    print("rows:", ROW_COUNT)
    print("viewport jumps per sample:", ITERATIONS)
    print("warmup samples:", WARMUP_SAMPLES)
    print("measured samples:", SAMPLES)
    print(
        "list viewport mean p50 (us):",
        Float64(list_timings[50]) / 1_000.0,
    )
    print(
        "list viewport mean p95 (us):",
        Float64(list_timings[95]) / 1_000.0,
    )
    print(
        "table viewport mean p50 (us):",
        Float64(table_timings[50]) / 1_000.0,
    )
    print(
        "table viewport mean p95 (us):",
        Float64(table_timings[95]) / 1_000.0,
    )
