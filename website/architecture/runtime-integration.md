# Runtime integration

MojoTUI separates application coordination from task execution.

## The adapter boundary

The application framework describes commands and subscriptions. Runtime adapters interpret those descriptions, manage task lifetimes and deliver concrete messages back to the application. This keeps the stable application model independent of a particular async executor.

## Why not build another executor?

A terminal UI framework should not need to own a general-purpose networking and task runtime. Reimplementing that machinery would increase scope and create unnecessary competition with the language ecosystem.

## Current maturity

The runtime-neutral adapter contract is the intended stable boundary. A concrete integration with Mojo's general task runtime is dependent on supported public runtime APIs. The project avoids depending on private runtime internals.

[Runtime adapter contract](https://github.com/zharia/mojotui/blob/main/RUNTIME.md)
