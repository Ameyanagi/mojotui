# MojoTUI 0.1.1 / 0.2.0 repeated benchmark results

**Run:** [Mojo 1.0.0 vs 1.2.0 repeated benchmark comparison](https://github.com/zharia/mojotui/actions/runs/47521792695)  
**Artifact:** `mojo-1.0.0-vs-1.2.0-repeated-benchmarks` (GitHub artifact ID `15933308262`)  
**Harness revision:** `a996c85dedd1e167a113fd6d9e069632dbd06456`  
**Report date:** 2026-12-05

## Executive finding

The repeated comparison provides credible evidence of substantial improvement in editor middle-edit and undo/redo workloads. Rendering is generally encouraging, particularly unchanged-frame rendering, but full-frame results vary between rounds. List/table viewport p50 is effectively unchanged; their p95 results are noisy and warrant another controlled run before any optimisation is attempted.

**Do not attribute these results solely to Mojo 1.2.0.** This is a release-to-release comparison between MojoTUI 0.1.1 / Mojo 1.0.0 and MojoTUI 0.2.0 / Mojo 1.2.0. Dependency composition changed, including the Unicode-width implementation and vendored Moji integration. The harness overlay controls workload drift; it does not isolate compiler effects.

## Environment and protocol

- Hosted macOS ARM64 virtual machine; Apple M1 virtual CPU, 3 virtual cores, 7 GB RAM.
- macOS kernel 24.6.0.
- Baseline compiler: Mojo 1.0.0 (`ed45d567`).
- Candidate compiler: Mojo 1.2.0 (`2016d0cd`).
- Baseline source: `8495fe460b20745591fab1cf9f925e685b774bed`.
- Candidate source: `e37966e54beb619a05e2378f0b58102f69e63777`.
- Four complete rounds, alternating execution order A/B, B/A, A/B, B/A.
- Identical benchmark harness source overlaid onto both immutable source revisions.
- Raw output and host/compiler metadata retained in the workflow artifact.

The render suite reports per-workload means. The collections suite uses five warm-up samples and 31 measured sample means. The large-list suite reports p50/p95 across 31 independent samples (frame values are 100-frame batch means). The editor suite uses three warm-up samples and 15 measured samples. See [the benchmark protocol](../README.md) for workload definitions.

## Results

The percentages below are the median of the four paired per-round percentage changes, calculated as `(candidate / baseline - 1) × 100`. Negative values indicate the candidate was faster. This paired calculation avoids treating the four rounds as one large homogeneous sample.

### Rendering

| Workload | Paired median change | Per-round changes |
|---|---:|---|
| Full 80×24 ANSI frame | **−9.2%** | +3.6%, −22.0%, −31.6%, +5.1% |
| One-cell ANSI change | +0.8% | +5.7%, −2.0%, −25.4%, +3.6% |
| Unchanged 80×24 frame | **−10.5%** | −2.9%, −18.0%, −0.9%, −40.6% |

Unchanged-frame rendering improved in every round. Full-frame rendering improved in two rounds and regressed in two; its paired median nevertheless favours the candidate. One-cell rendering should be considered neutral.

### 50,000-row list and table viewport jumps

| Workload | p50 paired median | p95 paired median | p50 per-round changes | p95 per-round changes |
|---|---:|---:|---|---|
| List | +2.1% | +31.4% | −5.1%, +23.0%, +9.2%, −22.5% | −8.1%, +92.2%, +70.8%, −25.0% |
| Table | +1.5% | +36.8% | −7.6%, +35.0%, +10.6%, −17.5% | +2.8%, +145.1%, +70.9%, −16.0% |

The p50 results are effectively neutral. The p95 figures suggest a possible tail-latency regression, but the round-to-round dispersion is substantial. In particular, rounds two and three are markedly worse while round four improves. Treat this as an unresolved measurement signal, not proof of a structural regression.

### Editor (10 MiB document)

| Workload | p50 paired median | p95 paired median | p50 per-round changes |
|---|---:|---:|---|
| Middle edit | **−49.9%** | **−46.3%** | −56.7%, −52.0%, −47.7%, −44.5% |
| Undo/redo history operation | **−51.2%** | **−34.4%** | −51.6%, −61.1%, −50.8%, −50.9% |
| Editor viewport render | **−11.4%** | **−6.5%** | −14.1%, −33.0%, +3.0%, −8.7% |

Middle-edit and history-operation p50 improved in all four rounds, with unusually consistent effect sizes. Editor viewport p50 improved in three of four rounds. The editor is the strongest positive finding in this comparison.

### Eager and virtual 50,000-row lists

| Workload | Metric | Paired median change |
|---|---|---:|
| Eager list | Construction p50 | −11.6% |
| Eager list | Construction p95 | +12.6% |
| Eager list | Frame batch p50 | −2.4% |
| Eager list | Frame batch p95 | −10.0% |
| Virtual list | Construction batch p50 | +40.0% |
| Virtual list | Construction batch p95 | −27.1% |
| Virtual list | Frame batch p50 | −8.6% |
| Virtual list | Frame batch p95 | −10.7% |

The virtual-list construction batch values are single-digit nanoseconds (baseline 5 ns p50; candidate 7–18 ns p50). These values are at or near the timer-resolution floor; percentage changes are meaningless and must not be interpreted as a real regression. The frame-batch results are more useful and favour the candidate modestly.

## Interpretation

### High-confidence observations

1. **Editor middle edits and undo/redo are substantially faster.** The p50 improvement repeats across all four paired rounds. This is sufficiently consistent to regard as a real release-level improvement, subject to the attribution caveat.
2. **Unchanged-frame rendering is faster.** All four rounds favour the candidate.
3. **List/table viewport p50 is broadly unchanged.** There is no persuasive evidence of a median-performance regression requiring corrective work.

### Unresolved observations

1. **List/table p95 variability is high.** Candidate p95 is materially worse in rounds two and three but not round four. Repeat under a less noisy or dedicated runner before diagnosing implementation behaviour.
2. **Full-frame rendering is variable.** The paired median favours the candidate, but two rounds regress.
3. **Eager construction p95 is mixed.** The p50 improvement does not translate into a consistent tail improvement.
4. **Virtual construction timing is below useful measurement resolution.** It needs a different measurement strategy if this operation is to be compared.

## Engineering decision

**No list, table, editor, or rendering implementation changes are justified by this comparison alone.**

Recommended sequence:

1. Preserve this result as the release-comparison record.
2. Keep the editor implementation unchanged; the repeated evidence is positive and does not point to a regression requiring intervention.
3. Do not rewrite list/table viewport logic based on p95 alone. First rerun the comparison on a dedicated or less contended runner, ideally with more independent rounds.
4. If collection tail latency remains elevated, add raw per-sample distribution export and investigate scheduler/VM interference before profiling widget internals.
5. If compiler attribution becomes important, run a controlled compiler experiment using the same source tree and dependency set under both compiler versions, where compatibility permits.

## Limitations

- Four paired rounds are still only four independent round-level comparisons. The 15 or 31 within-round samples improve each round's estimate but do not turn the experiment into dozens of independent machine-level replications.
- A hosted virtual machine can exhibit contention and scheduling variance. The collection p95 volatility is a warning against overinterpretation.
- The benchmark compares two complete releases, not just two compiler versions.
- The virtual-list construction timings approach the timer floor.
- These results should not be compared directly with historical Apple M4 profiling figures in the benchmark README.

## Reproduction and raw evidence

The workflow artifact contains all raw suite outputs, all four rounds, the benchmark harness revision, and host/compiler metadata:

[Workflow run and downloadable artifact](https://github.com/zharia/mojotui/actions/runs/47521792695)

The artifact is retained by GitHub according to the workflow artifact retention policy. Preserve it alongside any future published performance claim.
