# Performance

MojoTUI aims to make rendering cost visible and measurable rather than relying on vague claims about being fast.

## Design targets

- Changed 80×24 frames should comfortably exceed 60 frames per second.
- Rendering work should be proportional to visible content.
- Input should be reflected within one frame under ordinary load.
- Large-list viewport jumps should not require eager construction of every row.
- Editor operations should avoid whole-document scans per keystroke.

These are project targets, not blanket guarantees for every terminal, workload or machine.

## Measurement

Benchmarks cover full, changed and unchanged frames; layout; width lookup; parsing; editor operations; and large-list navigation. Profiles and reproduction commands belong in the repository's benchmark documentation.

## Optimise with evidence

The project prefers straightforward data structures first. Complexity such as custom allocators or broader unsafe operations requires benchmark evidence and separate review.

[Benchmark documentation](https://github.com/zharia/mojotui/blob/main/benchmarks/README.md)
