# MojoTUI ontology

The ontology defines the meaning of MojoTUI's principal concepts, their relationships, ownership and invariants. It is the normative vocabulary for architectural discussion and future design work.

**Start with the canonical [MojoTUI ontology in the repository](https://github.com/zharia/mojotui/blob/main/docs/ontology.md).** That document covers:

- the distinction between values, state, descriptions, processes, artifacts and boundaries;
- the identity and responsibility of terminals, sessions, frames, buffers, widgets, layout, events, contextual keymaps and application concepts;
- package dependency direction and lifecycle relationships;
- ownership and lifetime rules;
- rendering, effect, cell-integrity and terminal-restoration invariants; and
- common conceptual errors and a design test for proposed abstractions.

Use it alongside the [architecture overview](/architecture/overview), [API map](/reference/api-map) and [API stability policy](/quality/api-stability). The ontology defines conceptual contracts; source and tests remain authoritative for executable behaviour. Its machine-readable dependency and boundary rules live in [`architecture/ontology.json`](https://github.com/zharia/mojotui/blob/main/architecture/ontology.json). The conformance checker is [`scripts/check-ontology.py`](https://github.com/zharia/mojotui/blob/main/scripts/check-ontology.py); run it with `pixi run ontology-check`. CI invokes it through the mandatory lint/check task graph, so prohibited dependency edges and structural boundary regressions fail validation.
