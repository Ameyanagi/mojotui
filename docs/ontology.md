# MojoTUI ontology

**Status:** Normative architectural vocabulary  
**Scope:** Public concepts, package responsibilities, lifecycle and invariants  
**Audience:** Contributors, maintainers, application authors and design agents

This document defines the conceptual model of MojoTUI. It is the reference for what the framework's principal entities mean, how they relate, and which component owns each responsibility. It complements rather than replaces [the architecture](../ARCHITECTURE.md), [API map](api.md), [stability policy](stability.md) and source code.

When implementation and this document disagree, the implementation is not silently redefined by prose: the discrepancy is an architectural defect to resolve. Update this ontology when a deliberate design change alters a concept, relationship, ownership rule or invariant.

## 1. Identity and scope

**MojoTUI is a typed, immediate-mode terminal user-interface toolkit for Mojo.** It provides:

1. a deterministic model for describing and rendering terminal-cell interfaces;
2. a presentation boundary that turns completed frames into terminal output;
3. input parsing and event delivery for interactive sessions;
4. an optional application coordinator for typed state transitions and effect descriptions; and
5. optional higher-level facilities, including widgets, forms and a text editor engine.

MojoTUI is not itself a terminal emulator, shell, general-purpose asynchronous executor, window system, retained scene graph, or application domain model.

The framework is deliberately separable. The rendering foundation can be used headlessly and without adopting the interactive application host. The editor document engine can be used without opening a terminal.

## 2. Ontological categories

The following categories are distinct. Similar names or convenient APIs do not make them interchangeable.

| Category | Meaning | Examples |
| --- | --- | --- |
| **Value** | Typed data describing geometry, appearance, content or intent | `Rect`, `Style`, `Text`, `TerminalCapabilities` |
| **State** | Mutable data whose lifetime is owned by an application or subsystem | application model, `ListState`, `Document`, terminal session state |
| **Description** | A value describing what should be rendered or what effect is desired | widget value, view result, `Command`, `Subscription` |
| **Process** | An operation that transforms or observes data | layout, rendering, parsing, update, diffing |
| **Artifact** | A concrete result produced by a process | `Buffer`, completed `Frame`, `FramePatch`, typed event |
| **Boundary** | A controlled interface between ownership or execution domains | backend trait, runtime adapter, POSIX platform layer |
| **External system** | A system MojoTUI observes or affects but does not own conceptually | terminal emulator, operating system, filesystem, task runtime |

A value may be immutable while describing mutable state. A widget may be reconstructed every frame while the application state it reads persists. A command may describe an effect without executing it. These distinctions are foundational.

## 3. Core entities

### 3.1 Terminal and terminal session

A **terminal** is the external interactive text-grid environment: a terminal emulator or compatible endpoint that accepts terminal control sequences and presents character cells. It owns its own cursor, modes, dimensions and interpretation of protocol sequences.

A **terminal session** is MojoTUI's scoped interaction with that environment. It coordinates process-side terminal configuration and enabled features such as raw input, alternate screen, cursor visibility, bracketed paste and mouse capture. It has a lifecycle and a restoration obligation.

The session is not the terminal emulator. It cannot guarantee restoration after an uncatchable process termination such as SIGKILL, nor can it force every terminal to implement every protocol extension.

### 3.2 Geometry

**Geometry** describes the discrete space in which a frame is rendered.

- A `Point` identifies a coordinate.
- A `Size` describes extents.
- A `Rect` describes a rectangular region with an origin and extent.
- A **viewport** is the rectangle currently available for a rendering transaction.
- A **constraint** expresses a sizing requirement used by the layout allocator.

Geometry is expressed in terminal columns and rows, not pixels. A rectangle is a value; it does not allocate memory or own a rendering surface.

### 3.3 Cell, buffer and frame

A **cell** is the atomic terminal-grid presentation unit. It carries a grapheme symbol, its display width, resolved style and, where required, continuation information for a multi-column grapheme.

A **buffer** is a finite rectangular collection of cells. It is the principal render target and a concrete artifact, not an application model or terminal device.

A **frame** is a presentation transaction associated with a particular `Terminal`. It binds a viewport and render buffer to the terminal's frame lifecycle. A **completed frame** is the result of rendering that is ready to be compared and presented.

A **frame patch** is a backend-facing description of the cell changes required to present a completed frame relative to the last successfully presented frame. It is not a second authoritative UI model.

The `Terminal` owns frame sequencing and presentation history. A frame is accepted only by the terminal that created it. Presentation history advances only after successful output.

### 3.4 Text and style

**Text** is logical content. A `Span` is a styled segment, a `Line` is an ordered sequence of spans, and `Text` is a sequence of logical lines. Text is not inherently a rectangle or a buffer.

A **style** describes resolved appearance for cells. A **style patch** describes requested changes that compose with a base style. The distinction matters: patches preserve intent; resolved styles are suitable for concrete cells.

A **grapheme cluster** is a user-perceived text unit; its terminal display width may be zero, one or multiple columns. The low-level scalar/grapheme measurement primitive belongs to `core` because `Cell` uses it to enforce the cell-footprint invariant. The richer text package builds on that primitive and retains compatibility exports for the established text-width API. MojoTUI must not assume one Unicode scalar or byte equals one terminal column. A wide grapheme occupies a leader cell and continuation cell(s) as represented by the buffer model.

### 3.5 Widget

A **widget** is a composable rendering value that knows how to draw within an explicitly supplied rectangle and render target. It describes a visual component; it is not a window, process, event loop, or owner of the entire screen.

Widgets are used in an immediate-mode composition: the view constructs or selects widget values for the current frame, and those values render into the frame's buffer. Reconstructing a widget value does not imply reconstructing the state associated with it.

A **stateful widget** is a widget whose rendering or interaction uses separately supplied state. That state is owned by the caller/application and passed explicitly; it is not secretly retained by the widget value. A **stateless widget** needs no such persistent interaction state.

### 3.6 Layout

**Layout** is a geometry-allocation process. It takes a containing rectangle and sizing constraints and derives child rectangles. It does not render those children, own their state, or infer application semantics.

Layout output is geometry, not a widget tree. MojoTUI's allocator is a bounded constraint-based layout mechanism, not a general-purpose global constraint solver.

### 3.7 Theme and terminal capabilities

A **theme** is application-level intent for visual appearance, including choices such as semantic colours and styles.

**Terminal capabilities** are explicit facts or conservative configured assumptions about the presentation target, such as colour profile, background appearance and supported output features. They are inputs to resolution and presentation policy, not values discovered during pure widget rendering.

An **adaptive colour** is unresolved appearance intent that selects an appropriate colour according to terminal capabilities. A **resolved colour** is concrete output data. Buffers and frames contain resolved styles; they do not carry unresolved theme policy.

### 3.8 Event and input parser

An **input event** is a typed observation of user or terminal activity, such as a key, mouse action, paste, focus change or resize.

An **input parser** incrementally transforms a byte stream into typed events. It must tolerate partial sequences and bounded input. It does not decide application meaning.

A **keymap** interprets typed key observations as contextual, timed sequences and produces typed semantic actions. It belongs to the input/event layer: it does not own the application model or execute the actions it resolves. The application package retains a compatibility re-export for existing import paths; editor controllers depend directly on the event-layer contract.

A **reactor** observes readiness of operating-system descriptors and provides the host with input availability. It does not own application state or interpret domain commands.

Events are observations, not state transitions. An event becomes an application message only through an application-defined or framework-provided mapping.

### 3.9 Application model, message, update and view

The optional application architecture uses four distinct concepts:

- **Model:** the application's authoritative state required to determine its current behaviour and interface.
- **Message:** a typed statement that something happened or a result became available.
- **Update:** a sequential transition from a model and message to a new model plus effect descriptions.
- **View:** a description of the interface derived from the current model.

The model belongs to the application runtime, not to widgets or the terminal. The update function is the state-transition authority. The view is a rendering description; it must not perform I/O, execute effects or mutate the model.

The view is evaluated to construct the current frame. It need not be a retained tree and is not a second state store.

### 3.10 Commands, subscriptions and runtime adapters

A **command** describes a one-off effect to be carried out outside the update transition. A **subscription** describes a continuing source of messages, identified and reconciled over time.

A **runtime adapter** is the boundary through which a concrete task runtime interprets commands and subscriptions and returns typed messages. The adapter owns runtime-specific tasks, futures, channels and handles. MojoTUI's application coordinator does not become that executor.

A **runtime scope** is the scoped interface through which application effect descriptions are forwarded to the adapter. The **application host** coordinates sequential updates, adapter interaction and frame transactions. The **terminal application host** additionally owns terminal session and input infrastructure.

### 3.11 Editor document and editor widget

An **editor document** is the logical text data being edited, including its content and document-level edit history semantics. An **editor engine** applies editing operations, selections and transactions to a document.

An **editor widget** is a visual/interactive projection of editor state into a terminal frame. It is not the document itself. The document and engine can exist without a terminal or rendered widget.

A **form control** is a higher-level interaction component. Text-entry controls may use editor machinery, but a form is not a second document model or an application model.

## 4. Relationships and dependency structure

The following diagram expresses the conceptual path. It is not a mandatory call graph for every application.

```mermaid
flowchart TD
  T["External terminal"] <-->|"terminal protocol"| S["Terminal session"]
  S --- H["Terminal host"]
  I["Input bytes"] --> P["Input parser"] --> E["Typed input events"]
  E --> M["Application messages"]
  M --> U["update(model, message)"]
  U --> A["New application model"]
  U --> C["Commands / subscriptions"]
  C --> R["Runtime adapter"]
  R --> M
  A --> V["view(model)"]
  V --> W["Widget composition"]
  W --> L["Layout allocation"]
  L --> B["Cell buffer / completed frame"]
  B --> D["Frame diff"]
  D --> F["Frame patch"]
  F --> BE["Terminal backend"]
  BE --> T
  B -.-> HE["Headless inspection"]
```

The rendering dependency direction is:

```text
core values, Unicode cell width and buffer contracts
            ↑
      rich-text primitives
            ↑
         widgets

terminal presentation ───── consumes core frame/buffer contracts
event parsing/keymaps/reactor ─ produces typed observations and key resolutions
application coordinator ──── coordinates messages, updates and effects
editor engine ────────────── owns document editing semantics
forms ────────────────────── compose higher-level controls
platform boundary ────────── serves narrowly scoped OS/FFI operations
```

Higher-level packages may depend on lower-level contracts. The core renderer must not depend on the application host, runtime adapter, terminal session, filesystem or a concrete terminal backend.

## 5. Ownership and lifetime

Ownership is part of the ontology, not an implementation detail.

| Entity | Authoritative owner | Typical lifetime |
| --- | --- | --- |
| Application model | Application runtime | Application lifetime |
| Widget interaction state | Application/caller | Across the interactions that need it |
| Widget value and view description | Current view evaluation | Usually one frame |
| Document and editor state | Editor/application | Editing session or document lifetime |
| Frame buffer | Frame/terminal transaction | One frame, with internal reuse permitted |
| Last-presented frame history | `Terminal` | Terminal lifetime |
| Terminal configuration and restoration data | `TerminalSession` | Session lifetime |
| Input parser state | Interactive host/input subsystem | Input stream or host lifetime |
| Command execution and task handles | Runtime adapter | Effect/subscription lifetime |
| Backend output policy and capabilities | Configured backend | Backend lifetime |
| Theme intent | Application | Application-defined |

A borrow does not transfer ownership. Passing state to a widget does not make the widget its owner. Rendering into a buffer does not transfer ownership of the buffer to the widget. The terminal host may coordinate resources, but it must close only resources it owns.

## 6. Canonical lifecycle

### 6.1 Headless rendering

1. The caller chooses a viewport and creates or supplies a buffer.
2. The caller creates widget values and any required widget state.
3. Layout derives child rectangles where needed.
4. Widgets render into the supplied buffer.
5. The caller inspects, snapshots, validates or otherwise consumes the result.

No terminal session, input parser, event loop or runtime adapter is required.

### 6.2 Interactive application

1. The host acquires the terminal session and establishes configured modes.
2. The host observes input and resize readiness; the parser produces typed events.
3. Input mappings turn observations into application messages.
4. The runtime processes messages sequentially through update transitions.
5. Update returns the next model and effect descriptions.
6. The adapter interprets effects and returns results as messages.
7. The view derives widget composition from the current model.
8. Widgets render into a frame for the observed viewport.
9. The terminal computes a patch against its last successfully presented frame.
10. The backend presents the patch; only successful presentation commits frame history.
11. On orderly exit or catchable failure, owned terminal resources are restored as far as the platform permits.

This sequence is conceptual. The host may schedule input, effects and frames according to deadlines and bounded message budgets, but it must preserve sequential model transitions and explicit ownership.

## 7. Invariants

The following are architectural invariants. A change that violates one requires an explicit design decision and an update to this document.

1. **Rendering purity:** widget rendering and view evaluation do not perform I/O, read clocks, query terminal state, execute commands or mutate the application model.
2. **Explicit inputs:** geometry, widget state, theme-derived styles and terminal capabilities enter rendering through explicit values or references.
3. **Single model authority:** the application runtime owns the authoritative model; widgets do not create competing copies of application state.
4. **Frame authority:** a `Terminal` owns its frame history and accepts only frames belonging to its own transaction lifecycle.
5. **Commit after presentation:** a failed backend write does not advance last-presented frame history.
6. **Cell integrity:** writes and clipping preserve complete grapheme/cell footprints; no operation may leave orphaned wide-cell continuations.
7. **Resolved output:** buffers contain concrete cell styles, not unresolved adaptive theme policy.
8. **Effect separation:** update describes effects; adapters execute them outside the update transition; effect results return as messages.
9. **Sequential transitions:** each application message is applied to the authoritative model in a defined sequential order.
10. **Bounded work:** parsing, queues and host turns have explicit bounds or budgets; large collections should render according to the visible viewport.
11. **Narrow platform boundary:** unsafe and FFI operations remain within the audited platform layer.
12. **No hidden executor:** the host coordinates work but does not silently become a general-purpose task runtime.
13. **Session restoration:** ordinary return and catchable failure paths attempt to restore terminal state through explicit ownership and cleanup.
14. **Backend independence:** core rendering semantics do not depend on ANSI escape sequences or a particular terminal emulator.

## 8. Important non-equivalences

These distinctions prevent recurring architectural errors.

| Do not conflate | Correct distinction |
| --- | --- |
| Terminal vs terminal session | External display/input endpoint vs process-side scoped control of it |
| Terminal vs backend | External environment vs implementation that presents frame patches |
| Frame vs buffer | Presentation transaction vs cell storage |
| Buffer vs screen | In-memory render artifact vs externally presented terminal state |
| Frame patch vs frame | Output delta vs completed render state |
| Widget vs widget state | Renderable value vs caller-owned persistent interaction data |
| Widget vs view | Reusable visual component vs application-derived composition |
| Layout vs rendering | Rectangle allocation vs drawing into a target |
| Text vs cells | Logical content vs terminal-grid representation |
| Style patch vs style | Composable intent vs resolved appearance |
| Theme vs capabilities | Application visual intent vs target presentation facts |
| Input event vs message | External observation vs application-defined semantic input |
| Message vs command | Something to process vs effect to request |
| Command vs execution | Effect description vs adapter-performed work |
| Subscription vs command | Ongoing message source vs one-off effect |
| Application host vs executor | Coordinator vs concrete task runtime |
| Editor document vs editor widget | Logical editable data vs its rendered interaction surface |
| Form vs application model | Input component vs authoritative domain state |
| Immediate mode vs stateless application | Rebuilt frame description vs persistent application state |

## 9. Design decision test

When proposing a new concept or API, answer these questions before adding it:

1. **What kind of thing is it?** A value, state, description, process, artifact, boundary or external system?
2. **Who owns it?** Identify the single authority responsible for mutation and lifetime.
3. **What does it depend on?** State the lowest architectural layer it requires.
4. **What does it produce or observe?** Distinguish inputs, outputs and side effects.
5. **Is it deterministic?** If not, identify the external dependency and isolate it behind a boundary.
6. **What is its lifecycle?** Define creation, use, completion, failure and cleanup.
7. **What invariant does it preserve?** Include tests that falsify the contract.
8. **Can it be used headlessly?** If not, explain why the terminal boundary is genuinely required.

A proposed abstraction that cannot answer these questions is not yet sufficiently defined for the public architecture.


## 10. Source of truth and maintenance

This ontology defines conceptual meaning and normative relationships. The following sources have distinct authority:

- **This document:** terminology, entity identity, ownership concepts and architectural invariants.
- [Architecture](../ARCHITECTURE.md): current package boundaries, implementation structure and data flow.
- [API map](api.md): exported names and usage-oriented API inventory.
- [Stability policy](stability.md): compatibility expectations for public surfaces.
- **Source and tests:** executable behaviour and compiler-checked contracts.

Do not use the ontology as a substitute for checking source signatures. Do not change an invariant merely to make an implementation convenient. When the architecture intentionally evolves, update the ontology, architecture documentation, affected API guides and tests together.

## 11. Executable conformance

The conceptual rules above are backed by a machine-readable contract at
[`architecture/ontology.json`](../architecture/ontology.json). It records the
permitted package dependency edges, packages that must remain pure, the
audited platform boundary, source-level structural contracts, and a verification
evidence map for each architectural invariant. Every invariant is classified by
its enforcement mechanism (static, structural or behavioural) and points to the
relevant checker, test suite or source contract.

Run the conformance gate directly:

```sh
pixi run ontology-check
```

The gate is also a dependency of `pixi run lint` and therefore of the aggregate
`pixi run check` used by CI. It fails when:

- a package imports an undeclared or forbidden architectural dependency, or the declared package graph contains a cycle;
- a pure rendering package imports terminal, filesystem, clock, OS or FFI
  facilities;
- unsafe pointer or FFI tokens escape the explicitly allowlisted POSIX module;
- a required ownership or composition boundary disappears from its source
  module; or
- a package declared by the ontology has no corresponding Mojo source.

The checker contains parser and positive/negative dependency self-tests. It is
deliberately a structural conformance gate, not a claim that static scanning
proves all runtime semantics. Behavioural invariants such as failed-frame
commit semantics, grapheme-cell integrity, sequential model updates and
terminal restoration remain subject to the existing Mojo unit, compile-fail,
headless and PTY tests.

**Change protocol:** an intentional dependency or ownership change must update
the ontology, machine-readable contract, affected source, and tests in the
same change. Do not widen an allowed dependency merely to silence a failure;
justify the new edge against the design test in section 9.
