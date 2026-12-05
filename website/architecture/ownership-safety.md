# Ownership and safety

MojoTUI treats ownership and unsafe operations as architectural constraints.

- The application owns its model.
- Widgets receive values and explicit state.
- A frame is borrowed for one render transaction and must not be retained.
- The terminal owns session state and frame history.
- Adapters own the effects they execute and return results as messages.

## Static contracts

The public API favours typed values, trait-constrained generics and compile-time composition. Dynamic escape-hatch types are excluded from the library's stated type policy.

## Narrow unsafe boundary

Unsafe and FFI operations are confined to small private platform modules. Each operation requires a safety explanation, documented invariants and focused tests. A C shim does not make an operation safe; it remains part of the audited boundary.

## Safe by default

The intended default unsafe budget is zero. CI audits the allowlist and rejects unsafe or FFI operations outside the approved platform boundary.

[Type-safety policy](https://github.com/zharia/mojotui/blob/main/TYPE_SAFETY.md)
