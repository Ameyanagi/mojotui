# Application model

MojoTUI's application layer follows a typed model/message/update/view structure.

- **Model:** application-owned state required to produce the current interface.
- **Message:** a concrete event such as user input, timer tick, file result or adapter response.
- **Update:** a sequential state transition that returns commands describing required effects.
- **View:** deterministic rendering of the current model without mutation or I/O.

## Commands and subscriptions

Commands represent one-off effects. Subscriptions describe ongoing event sources with stable identities. Adapters interpret those descriptions and deliver results as new typed messages.

## Concurrency and stale results

Background work may finish after the model has moved on. Applications should use operation keys or generations so stale search, highlight, completion or file results cannot overwrite newer state.

## Deliberate boundary

MojoTUI provides application coordination, not a competing general-purpose async executor. Runtime integration remains behind an adapter boundary.
