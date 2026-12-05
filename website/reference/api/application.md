# Application API

The `app` package supplies an optional typed application coordinator. It defines model/message/update/view contracts, effect descriptions, message queues, focus and hit testing, keymaps, runtime adapters and terminal hosts. It does **not** implement a general-purpose asynchronous executor.

**Import:** `from mojotui.app import ...`  
**Convenience import:** public application names are re-exported from `mojotui`.

## Application contract

### `Application`
Trait implemented by an application. Its associated types define `Model`, `Message` and `Effect`. The contract includes:

- `init()` — create the initial model and startup commands.
- `update(model, message)` — sequentially transition model state and return an `UpdateResult`.
- `view(model, area, buffer)` — render the current model into the supplied buffer.
- `subscriptions(model)` — describe continuing message sources.
- `on_input`, `on_tick`, `on_resize` — optional hooks mapping host observations into application messages.

The view is a rendering operation: it must not execute commands, perform I/O or mutate the authoritative model.

### `InitResult[Model, Effect]`
Result of application initialization. `InitResult.ready(model)` creates an initial result; `take_model()` transfers out the model and `take_commands()` transfers startup commands.

### `UpdateResult[Effect]`
Result of one update transition. Factories:

- `unchanged()` — no model change/redraw request.
- `redraw_only()` — request a redraw without commands.
- `exit(redraw=False)` — request orderly shutdown, optionally with a final redraw.

`take_commands()` transfers the requested commands to the host/adapter.

### `dispatch(application, model, message)`
Typed helper for dispatching a message through the application's update contract.

### `subscriptions(application, model)`
Typed helper to obtain the current desired subscription set.

### `render_application(application, model, area, buffer)`
Typed helper to render the application view into a caller-supplied buffer.

## Effects and asynchronous coordination

### `ControlFlow`
Nominal result describing whether the application continues or exits.

### `Command[Effect]`
Move-owned one-off effect description. Construct from an application effect value; `Command.tracked(effect, operation)` associates it with an operation generation. `cancellation_token()` returns the optional cancellation token. A command is data for the adapter to execute; constructing it does not execute it.

### `Subscription[Effect]`
Move-owned description of an ongoing effect/message source. Subscriptions are reconciled by stable identity and revision rather than blindly restarted on every frame.

### `SubscriptionDelta[Effect]`
The additions/removals needed to reconcile current active subscriptions with the application's desired subscriptions.

### `SubscriptionTracker`
Tracks active subscription IDs and revisions. `active_count()` reports active entries; `reconcile(desired)` produces a delta.

### `OperationId`
Stable operation key plus generation. It distinguishes a current request from a stale completion for the same logical operation.

### `CancellationToken`
Value identifying an operation generation whose cancellation can be checked through its tracker.

### `OperationTracker`
Tracks operation generations. `begin(key)` creates a new generation; `cancel(key)` invalidates the current generation; `is_current(operation)` tests freshness; `is_cancelled(token)` tests cancellation.

### `OperationResult[Message]`
A message paired with the operation that produced it.

### `accept_operation_result(tracker, result)`
Checks whether an operation result still belongs to the current generation before its message is accepted. Use this to prevent stale asynchronous results from overwriting newer model state.

## Runtime adapter boundary

### `RuntimeAdapter`
Trait that binds one concrete `ApplicationType` and interprets application effects. Its contract includes `execute(command)`, subscription `start`/`stop`, `take_messages()`, optional `next_deadline_ns()`/`on_deadline(now_ns)`, and `close()`.

The associated application type fixes the effect and message types at compile time. Runtime-specific futures, tasks, channels and handles remain inside the adapter. Adapter work returns typed messages; it does not mutate the model directly.

### `NoopAdapter[Application]`
Adapter for applications with no external effects. It provides the same typed boundary without a concrete task runtime.

### `RuntimeScope[Adapter]`
Scoped owner of an adapter. `execute_commands` forwards commands; `apply_subscription_delta` starts/stops subscriptions; `take_messages` drains adapter messages; `next_deadline_ns` and `on_deadline` expose optional scheduling; `close` shuts down owned adapter resources.

## Runtime and clocks

### `Clock`
Trait exposing `now_ns()`. It makes time an explicit dependency of runtime scheduling and enables deterministic tests.

### `SystemClock`
Clock backed by the system monotonic time source.

### `ManualClock`
Deterministic clock for tests. `advance(nanoseconds)` and `set(nanoseconds)` control its value.

### `ApplicationRuntime[Application, Clock]`
Coordinates one application model, sequential message processing, startup commands, subscription reconciliation and redraw requests. Key methods:

- `now_ns()`
- `request_redraw()`
- `take_startup_commands()`
- `process_one()` — process at most one queued message and return its update result.
- `reconcile_subscriptions()`
- `render_if_needed(...)`

It coordinates transitions; it does not run arbitrary asynchronous effects itself.

## Message queue

### `MessageClass`
Nominal classification used by queue policy.

### `EnqueueResult`
Nominal result describing whether an enqueue was accepted, coalesced or could not be accepted.

### `MessageQueue[Message]`
Bounded move-aware queue. Construct with a capacity (default 256).

- `len(queue)`, `is_empty()`
- `can_accept_lossless()`
- `enqueue_lossless(message)` — preserve a message or report that it cannot be accepted.
- `enqueue_latest(key, message)` — coalesce replaceable latest-value messages by key.
- `dequeue()` — return the next message or `None`.

Use lossless enqueue for events that must not disappear. Latest-value coalescing is appropriate for replaceable observations such as a pending resize or tick, not commands or user actions.

## Focus and hit testing

### `FocusId`
Stable identifier for a focusable control.

### `FocusManager`
Caller-owned focus order and nested focus scopes. `set_order(ids)` validates the active order; `current()` returns the current optional ID; `focus(id)` selects a member; `next()` / `previous()` traverse; `push_scope(id, members)` and `pop_scope()` manage nested scopes; `scope_depth()` reports nesting.

### `Hit`
Resolved hit-test result, including registered ID, absolute point and local point.

### `HitMap`
Frame-scoped hit-test registry. Construct with the frame rectangle; `reset(frame)` clears registrations and resets clipping. `push_clip(area)` / `pop_clip()` manage nested clip regions; `register(id, area, z_index=0)` registers a hit region; `hit(point)` returns the topmost matching hit or `None`; `region_count()` reports registrations.

Hit maps describe interaction geometry. They do not dispatch application messages themselves.

## Key mapping

### `KeyChord`
Semantic key plus modifier combination. Construct directly, with `KeyChord.from_event(event)` or `KeyChord.character(...)`; `equals(other)` compares chords.

### `KeyResolution[Action]`
Result of resolving an input chord, including whether a binding matched or a prefix is pending.

### `KeymapState[Action]`
Caller-owned pending-sequence state. `clear()` resets it.

### `Keymap[Action]`
Context-sensitive key binding table with sequence timeout (default 500 ms). `bind(...)` registers a chord sequence; `bind_key(...)` is the single-key convenience. `resolve(...)` handles either semantic chords or full `KeyEvent` values, with context and current time; `flush(...)` resolves an expired pending sequence. Full key events allow releases to be ignored while preserving pending sequence state.

## Host scheduling

### `HostSchedule`
Deadline coordinator for independent tick, Escape ambiguity, frame cadence and adapter deadlines. Methods include `start(now_ns)`, `arm_escape(now_ns)` / `clear_escape()`, `request_frame(now_ns)` / `mark_frame(now_ns)`, `set_runtime_deadline(deadline)`, due checks and `poll_timeout_ms(...)`.

### `HostStep`
Summary of one host turn: work performed, whether rendering occurred and whether the application should continue.

### `ApplicationHost[Application, Adapter, ...]`
Coordinates the application runtime, bounded message queue, runtime adapter scope and terminal frame transactions without owning a POSIX terminal session. It supports `start`, lossless `enqueue`, replaceable `enqueue_latest`, input/tick/resize delivery, adapter-message collection, `render_if_needed`, bounded `step(render=True)` and `close`.

### `TerminalApplicationHost[...]`
Interactive host that additionally owns `TerminalSession`, `PosixReactor` and `InputParser`. `poll_once()` performs one scheduled turn; `run()` runs until orderly exit; `close()` closes owned resources. It handles parser Escape deadlines, event draining and terminal lifecycle.

### `run(application, ...)`
Convenience entry point for running an interactive terminal application through the host. It owns the resources it constructs and follows the host's cleanup path.

## Sequencing and correctness

- Model updates are sequential. An adapter never writes into the model directly.
- Commands and subscriptions are descriptions; adapters execute and reconcile them.
- Adapter results re-enter the application as typed messages.
- Message queues and host turns are bounded. Lossless work must not be silently dropped; only explicitly replaceable latest-value messages should be coalesced.
- Operation generations prevent stale work from mutating current state.
- The host coordinates a runtime but does not become the runtime.

## Exported names and helpers

The package also exports `ApplicationHost`, `ApplicationRuntime`, `Command`, `InitResult`, `KeyResolution`, `Keymap`, `KeymapState`, `MessageQueue`, `OperationResult`, `NoopAdapter`, `RuntimeScope`, `Subscription`, `SubscriptionDelta` and `TerminalApplicationHost` as the principal generic/runtime types. Its free helpers are `accept_operation_result(...)`, `dispatch(...)`, `render_application(...)`, `run(...)` and `subscriptions(...)`. All are described above; exact generic constraints and associated types are compiler-checked in the linked source modules.

## Keymap compatibility

`KeyChord`, `Keymap`, `KeymapState` and `KeyResolution` remain available from `mojotui.app` and `mojotui.app.keymap` as compatibility re-exports. Their implementation and architectural ownership are in [`mojotui.event.keymap`](events). New integrations should import them from `mojotui.event`.

## Member index

- `InitResult`: `ready`, `take_model`, `take_commands`.
- `Application`: `init`, `update`, `view`, `subscriptions`, `on_input`, `on_tick`, `on_resize`.
- `UpdateResult`: `unchanged`, `redraw_only`, `exit`, `take_commands`.
- `Command`: `tracked`, `cancellation_token`.
- `OperationId`: `equals`; `OperationTracker`: `begin`, `cancel`, `is_current`, `is_cancelled`.
- `SubscriptionTracker`: `active_count`, `reconcile`; `SubscriptionDelta` carries added/removed subscriptions.
- `RuntimeAdapter`: `execute`, `start`, `stop`, `take_messages`, `next_deadline_ns`, `on_deadline`, `close`, `close_silently`.
- `RuntimeScope`: `execute_commands`, `apply_subscription_delta`, `take_messages`, `next_deadline_ns`, `on_deadline`, `close`.
- `Clock`: `now_ns`; `ManualClock`: `advance`, `set`.
- `ApplicationRuntime`: `now_ns`, `request_redraw`, `take_startup_commands`, `process_one`, `reconcile_subscriptions`, `render_if_needed`.
- `MessageQueue`: `len`, `is_empty`, `can_accept_lossless`, `enqueue_lossless`, `enqueue_latest`, `dequeue`.
- `FocusManager`: `set_order`, `current`, `focus`, `next`, `previous`, `push_scope`, `pop_scope`, `scope_depth`.
- `HitMap`: `reset`, `current_clip`, `push_clip`, `pop_clip`, `register`, `hit`, `region_count`.
- `KeyChord`: `from_event`, `character`, `equals`; `KeymapState`: `clear`.
- `Keymap`: `bind`, `bind_key`, `resolve`, `flush`.
- `HostSchedule`: `start`, `arm_escape`, `clear_escape`, `request_frame`, `mark_frame`, `set_runtime_deadline`, `tick_due`, `consume_tick`, `escape_due`, `frame_due`, `runtime_due`, `poll_timeout_ms`.
- `ApplicationHost`: `start`, `enqueue`, `enqueue_latest`, `can_enqueue_lossless`, `has_immediate_work`, `handle_input`, `handle_tick`, `handle_resize`, `pending_adapter_message_count`, `render_if_needed`, `step`, `close`.
- `TerminalApplicationHost`: `poll_once`, `run`, `close`.
- Free functions: `dispatch`, `subscriptions`, `render_application`, `accept_operation_result`, `run`.

## Source map

- [Application contracts](https://github.com/zharia/mojotui/blob/main/mojotui/app/contracts.mojo)
- [Effects and operations](https://github.com/zharia/mojotui/blob/main/mojotui/app/effects.mojo)
- [Adapters](https://github.com/zharia/mojotui/blob/main/mojotui/app/adapter.mojo)
- [Runtime](https://github.com/zharia/mojotui/blob/main/mojotui/app/runtime.mojo)
- [Host and scheduling](https://github.com/zharia/mojotui/blob/main/mojotui/app/host.mojo)
- [Queue](https://github.com/zharia/mojotui/blob/main/mojotui/app/queue.mojo)
- [Focus](https://github.com/zharia/mojotui/blob/main/mojotui/app/focus.mojo) · [Hit map](https://github.com/zharia/mojotui/blob/main/mojotui/app/hit_map.mojo) · [Keymap](https://github.com/zharia/mojotui/blob/main/mojotui/app/keymap.mojo)
- [Application model guide](/architecture/application-model) · [Runtime integration guide](/architecture/runtime-integration)
