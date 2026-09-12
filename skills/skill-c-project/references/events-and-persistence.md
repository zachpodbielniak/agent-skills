# Events, reconnects, and durable state

Read when adding subscriptions, live views, replay, caches, transcripts, or service state storage. An event bus, a replay ring, and a durable log have different guarantees; document each separately.

## Event contract

Define event kind, stable entity/operation ID, source identity, sequence/cursor, timestamp, and typed payload. Assign ordering at the publisher that owns the stream. In-memory listeners receive a documented borrowed/ref-counted value; async delivery retains an independent lifetime. A transient progress event may intentionally be excluded from replay, but missing transient sequence numbers must not masquerade as lost durable state.

| Mechanism | Purpose | Required boundary |
|-----------|---------|-------------------|
| Signals/event bus | Notify active consumers | Context, order, callback lifetime |
| Bounded replay history | Recover recent disconnects | Capacity, cursor semantics, explicit completeness |
| Durable event log | Audit/recovery where promised | Append, privacy, rotation, recovery from partial writes |
| Current-state snapshot | Authoritative view now | Version/cursor aligned with subscription |

Do not label an ordinary mutable store “event sourced” unless state really can be rebuilt from its recorded events and that path is tested.

## Reconnect without silent stale state

1. Retain the last accepted cursor for this server/stream identity, not just its hostname.
2. Resubscribe and obtain an explicit complete/incomplete replay result. Define cursor zero, future cursors, invalid values, restart epochs, and empty history.
3. Deduplicate replayed events by stream identity and cursor where needed. Do not count replay as new user activity blindly.
4. If replay is incomplete, invalidate dependent caches and fetch authoritative state. Surface that resynchronization is occurring; an apparently connected stale view is misleading.
5. Close the snapshot/subscription race using a protocol-supported snapshot cursor plus replay, or subscribe and buffer while obtaining a versioned snapshot. Do not fetch a snapshot and later subscribe with no coverage of the gap.

Switching servers resets the stream identity/cursor and cancels the previous server's pending callbacks. A count derived by increment/decrement from events is safe only with complete delivery; otherwise invalidate it and query the owner. Rebuilds should be coalesced and non-reentrant.

## Durable writes

Use append-only records for histories that grow by appending; rewriting an entire stale in-memory history can truncate another writer's entries. Still define writer coordination, record framing, permissions, partial-write handling, size/rotation, and recovery. “Append” alone does not establish transactionality or crash durability. Flushing a userspace buffer and syncing storage are different guarantees.

For mutable snapshots/configuration, validate a complete candidate and replace atomically using the project's established file helper. Handle write failure without discarding the last good state. For database operations, use the repository transaction boundary and define how audit/event publication relates to commit. If a change and its event must never diverge, use transactional storage/outbox semantics; do not infer that guarantee from sequential function calls.

Scrub sensitive data before serialization into durable logs, events, and exports. Display-time redaction cannot remove secrets already persisted or sent to subscribers. Keep user-facing errors useful without including credentials in URIs, command lines, request bodies, or raw configuration.

## Example and verification

Disconnect a client at cursor 40, publish enough retained events to evict cursor 41, then reconnect. The client must receive an incomplete replay indication and replace its job list from a fresh snapshot. Restart the server with a new stream identity and prove cursor 40 is not reused blindly. Test duplicates, empty history, limits, an interrupted final log record, and secret redaction in the file itself.
