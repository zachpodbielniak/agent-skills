# Metadata-driven models and a shared write boundary

Read when building C full-stack CRUD, registries, persistence, reporting, or schema-derived forms. This is appropriate for repeated structured entities; a small utility does not need a generic entity framework.

## Preserve semantic metadata

A field declaration should retain the stable name, display label/help, semantic kind, declaration order, default, nullability/requiredness, validation bounds, enum choices, reference target, persistence flags, and exposure policy needed by consumers. Store that information in a field descriptor associated with the GObject property/type. Do not recompute it from `GType`: short text, long text, URI, and secret may all be strings.

Derive only the consumers the application actually has:

| Consumer | Uses |
|----------|------|
| GObject properties | Value type, default, notification contract |
| Schema/migrations | Column mapping, constraints, indexes, storage representation |
| Query vocabulary | Approved fields/operators and typed parsing |
| Forms/lists | Declared order, semantic widget, label, help, visibility |
| Serialization/tool schemas | Field types, permitted writes, nullability, redaction |
| Audit/validation | Meaningful diffs, constraints, reference semantics |

A registry is the single catalogue of entity types. A plugin registers an entity once; downstream consumers enumerate the registry. Do not scatter a second list of supported types into each frontend. Preserve names and enum values already persisted or exposed on the wire.

## Every writer passes the same checks

Define one repository/service save path that validates typed fields and cross-record invariants, enforces concurrency, performs the durable change, and records its audit/event semantics. Routes and tools perform authorization at their boundary and pass a complete actor context; internal operations must carry explicit authority rather than accidentally inheriting a more privileged route.

Cross-record validation belongs where storage is available. A field-level validator cannot prove a referenced row exists. For polymorphic references, document which invariants are database constraints and which are application checks; merely enabling database foreign keys does not create missing constraints. Run related checks and writes within the required transaction/locking boundary.

Use optimistic versions where multiple clients may edit a record: update by ID and expected version, detect zero matched rows, and return a conflict. A failed write must not leave an in-memory object appearing successfully persisted. Restore it or mark/refetch/discard it according to the contract. Do not retry a stale write with a newly fetched version while preserving old values; that bypasses conflict detection.

If approval/staging is part of this product, construct a typed candidate and immutable review diff, retaining the base version. Approval passes that same candidate through the normal save path, with current authority checked. A stale proposal is a conflict. Do not introduce approval as a default for unrelated applications.

## Safe queries and accurate storage

Resolve caller field names against metadata, map a closed operator set to fixed SQL fragments, quote identifiers through the backend, and bind values. Parameter binding cannot make an arbitrary caller-supplied table name safe. Reserve protocol/UI query names explicitly so `page` or `stage` does not become an unknown-field filter.

Choose storage representations from semantics. Exact decimal quantities may need integer units plus scale; money also needs currency. Avoid binary floating point for exact amounts and refuse undefined cross-unit/currency arithmetic. Enums need stable stored values. Multi-column boxed values need a documented null, comparison, aggregation, and migration contract.

Schema derivation is not a migration plan. For a new required column, define backfill/default behavior for existing rows; for renamed fields preserve or migrate existing data. Test fresh and populated databases. Preserve field metadata through inheritance and plugin registration, not only handwritten built-in types.

Separate sensitive fields from ordinary editable fields. Exclude them from generic output, forms, logs, and tool schemas where required, and expose any necessary credential-setting operation through a dedicated guarded path. If the save path uses “empty diff” to skip work, make sure legitimate updates are not accidentally excluded from that diff.

## Example and verification

An `Asset` type declares `name`, multiline `notes`, a nullable `owner` reference, and a stable `status` enum. One registration supplies generic CRUD, a form, and CLI field parsing. Test declared order/kinds, serialization round-trip, a nonexistent owner, a concurrent update, a disabled owning module, and an old database upgraded with the new enum field. Specialized inspection scheduling remains a service operation.
