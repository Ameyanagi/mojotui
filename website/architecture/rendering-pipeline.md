# Rendering pipeline

The rendering pipeline separates frame construction from terminal presentation.

1. **Prepare.** The terminal owns the viewport and begins a frame transaction. Resize is observed at the terminal boundary, not during widget rendering.
2. **Render.** The application view composes widgets into the stable frame. Widgets receive explicit geometry and render targets.
3. **Diff.** The terminal compares the completed frame with the last successfully presented frame and derives changed-cell patches.
4. **Present.** The backend emits terminal operations. Frame history advances only after successful presentation; failed output must not be mistaken for a committed screen.

## Why this boundary matters

A backend that receives changed cells does not need to own a second complete rendering model. A widget does not need to know how the terminal is configured. A headless backend can inspect the same frame data without emitting terminal bytes.

## Performance implications

Changed-cell rendering can reduce output when only a small region changes. It is not a promise that every workload is faster: benchmarks must establish the actual cost of buffer construction, diffing and presentation.

[Rendering guide](/mojotui/guide/rendering) · [Performance](/mojotui/quality/performance)
