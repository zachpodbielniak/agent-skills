## GObject design principles

Use the [shared type-choice and ownership rules](../conventions.md). The App scaffold below deliberately demonstrates an extensible type with `started`/`stopped` signals. Keep it derivable when specialization is part of the design; use the [final type pattern](../types/index.md) for a concrete leaf. Do not add inheritance or signals without consumers or a documented extension contract.

Use interfaces for capabilities shared across unrelated types, boxed values for records with explicit copy/ref semantics, and properties for meaningful introspection/binding/configuration. Preserve public ABI offsets when reserving or consuming class slots. Place files according to the target's existing layout; `src/boxed/` is an available scaffold convention, not a required directory for every value type.
