# MojoTUI benchmarks

Benchmarks measure rendering and editor workloads. They are reproducibility
tools, not standalone performance claims.

Run the current suites with:

```bash
pixi run bench
pixi run bench-editor
pixi run bench-collections
pixi run bench-large-list
pixi run profile-render-build
pixi run profile-large-list-build
```

When reporting results, record:

- CPU and architecture
- operating system and terminal environment
- Mojo and compiler version
- compiler options and build mode
- benchmark workload and input size
- warmup policy and iteration count
- reported metric and measurement method

Compare results only under equivalent conditions. Add representative workloads
and correctness checks before using a benchmark to guide optimization.

The render suite constructs both 80x24 buffers inside each measured operation,
then diffs and encodes ANSI into memory. It covers a fully changed frame, one
changed cell, and an unchanged frame. It deliberately excludes terminal I/O and
emulator painting.

The collections suite constructs 50,000 uniform list items and table rows before
measurement, then measures 500 distant 80x24 viewport jumps per sample. Five
warm-up samples are discarded; 101 independent sample means are retained in
acquisition order in the raw output, then sorted for nearest-rank p50/p95
reporting. At 101 samples, p50 and p95 use the 51st and 96th ordered values
respectively. Retaining acquisition order makes transient contention and
within-run drift inspectable rather than hiding them behind percentile
summaries. The suite isolates viewport adjustment and visible-row rendering
from collection construction.

The large-list suite reports nearest-rank p50/p95 construction and viewport
frame time for eager `List` and lazy `VirtualList` versions of the same 50,000
highlighted rows. Eager construction includes line highlighting, every
`ListItem`, the backing collection, and the `List` itself. Each frame value is
the mean of a 100-frame batch; p50/p95 are selected from 31 independent batch
means. The tiny lazy-construction value is likewise a per-widget mean from a
10,000-construction batch, which keeps timer resolution from dominating. The
suite also contains long-running modes for an operating-system sampling
profiler:

```bash
pixi run profile-large-list-build
.pixi/large-list-profile profile-eager &
sample $! 7 -file /tmp/mojotui-eager-profile.txt

.pixi/large-list-profile profile-virtual &
sample $! 7 -file /tmp/mojotui-virtual-profile.txt
```

The editor suite measures middle insert/delete operations, undo/redo history,
and 80x24 viewport rendering against a 10 MiB ASCII document. Each metric is
collected over independent samples after warm-up; editor setup and history
population are outside the corresponding timed region.

The profiling task requests `-O3 -g1`: optimized code plus line-table symbols.
Mojo 1.0 already defaults to optimization level 3, so this makes the evidence
reproducible rather than claiming a new speedup.

On an Apple M4 running macOS 26.5.1 on 2026-08-22, the optimized `v0.1.1`
candidate's eager profile attributed 2,679 of 5,966 steady-state main-thread
samples (44.9%) to constructing all rows. Allocation was the largest resolved
child, and peak physical footprint was 41.4 MiB. The lazy profile had no eager
construction phase and a 6.6 MiB peak footprint; its remaining visible-row
costs were rich-line highlighting/allocation and `Buffer.fill`. These are
grapheme-aware, variable-length object operations, so this change does not add
an unsafe or semantically invalid SIMD path.

The same compiled binary reported full eager widget construction at 99.963 ms
p50 and 101.082 ms p95. Its 100-frame batch means were 67.540 µs p50 and 68.380
µs p95 per frame. Lazy widget/provider construction batch means were 5 ns at
both p50 and p95; generating and highlighting the 24 visible rows produced
107.740 µs p50 and 109.970 µs p95 per frame. The optimized render suite measured
107.331 µs for a full 80x24 ANSI frame, 75.358 µs for a one-cell change, and
73.426 µs for an unchanged frame. Thus lazy formatting trades on-demand visible
formatting for removal of the 50,000-row startup phase and an 84% lower sampled
process peak in these two profiling workloads. Re-run the suites on the target
machine rather than treating these observations as universal constants.


## Mojo 1.0.0 / 1.2.0 release comparison

The `benchmark-comparison.yml` workflow runs the same benchmark source against
the MojoTUI 0.1.1 baseline and the MojoTUI 0.2.0 / Mojo 1.2.0 candidate on the
same macOS ARM64 runner. It overlays the benchmark harness from the pull request
onto both immutable source revisions, disables Pixi caching, and uses each
revision's committed lockfile. Four full rounds alternate execution order
(A/B, B/A, A/B, B/A) to reduce runner-order effects. Host/compiler metadata and
all raw suite output are uploaded as one workflow artifact.

The comparison is deliberately pinned to immutable revisions:

- Baseline: `8495fe460b20745591fab1cf9f925e685b774bed` (MojoTUI 0.1.1,
  Mojo 1.0.0).
- Candidate: `e37966e54beb619a05e2378f0b58102f69e63777` (MojoTUI 0.2.0,
  Mojo 1.2.0).

Run it by opening a pull request against `milestone/mojo-1.2.0`, or dispatching
the workflow manually from a branch containing the intended benchmark harness.
Preserve the workflow artifact with any published comparison.

This remains a release-to-release workload comparison, not a compiler-only
experiment: the framework dependency composition changed between revisions.
Using one benchmark harness controls workload drift, but it does not isolate
compiler effects from dependency/runtime effects. Do not attribute a measured
delta solely to Mojo 1.2.0. Likewise, do not compare these hosted-runner
results directly with the historical Apple M4 measurements above; compare the
two revisions within the same workflow execution and report runner metadata.

A valid report must retain raw output, identify failed or missing suites, and
compare matching metrics only. Do not infer a speedup from unlike metrics or
from the historical profile figures.
