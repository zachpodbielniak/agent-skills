# Libraries, providers, and observable models

Read when building a reusable library, adding interchangeable providers, or sharing session behavior between clients. Use [types](types/index.md) and [interfaces](interfaces/index.md) for complete C definitions.

## Split protocol mechanics from application semantics

1. Define neutral request/result types, a recoverable error domain, and optional capability interfaces.
2. Put shared transport mechanics in a base implementation: cancellation, timeouts, HTTP lifecycle or subprocess plumbing, and request-local storage.
3. Let adapters implement only the varying pieces: endpoint selection, serialization, authentication application, response parsing, or subprocess arguments and stream decoding.
4. Normalize results into the same domain types. Preserve structured calls, correlation IDs, attachments, usage, errors, and partial output; a flattened string cannot carry the contract of a structured response.
5. Keep orchestration above adapters: a controller owns active operations, history, retries allowed by the operation's semantics, and transitions between busy, waiting, cancelled, failed, and complete.

Use a derivable base only where implementations actually share lifecycle or transport behavior. Use a GInterface for capabilities shared by unrelated objects, such as streaming or event production. A plain `GObject *` argument accepting several families must validate implemented capabilities and document the accepted contract; it is not a substitute for one.

## One event stream, many renderers

Events should identify kind, operation/source, ordering, and typed payload. Document whether a callback borrows an event and how to retain it. Do not mutate or reuse an emitted event behind subscribers. Distinguish per-operation ordering from ordering across concurrent operations.

A controller folds events into observable blocks/records, for example a `GListModel` with item insertion/removal notifications and a separate block-change signal for streaming updates. Terminal, GUI, export, and web renderers read these same records. They own wrapping, colors, markup, and viewport state; the model owns content and operation relationships.

If a provider changes, preserve canonical history and project it through the new adapter. Seed history once when required by an external session, then send only the documented delta. State explicitly when an attachment cannot be represented. Never silently claim a successful context transfer after dropping tool results or images.

## Async and subprocess contract

Expose `_async`/`_finish` pairs for operations that can wait, with `GCancellable` and an explicit completion context. A synchronous function is for batch CLI callers and worker threads only, and its documentation says it blocks. The `_async` variant runs the blocking body on a worker thread, never on the caller's loop. Read [main-loop offload](main-loop-offload.md) and [async contexts](async-contexts.md) before implementing either.

For subprocess-backed adapters:

- Construct an argv vector; put large/sensitive payloads on stdin where supported. Avoid constructing shell commands from request text.
- Drain stdout and stderr concurrently. Bound buffered diagnostics and frame sizes; one full pipe must not deadlock the other.
- Decode framed output incrementally across read boundaries, including split UTF-8, multiple records per read, malformed records, and final EOF without a newline.
- Coordinate process exit, input completion, stream EOF, timeout, and cancellation through one request-owned completion state. Completing a request is distinct from reaping the child and releasing stream callbacks.
- Preserve stderr as diagnostics, check unsuccessful exit status even after valid partial output, and distinguish cancellation from protocol failure. Cancellation must stop owned work according to the subprocess contract, not merely abandon the callback.

## Public surface and packaging

Publish one umbrella include, explicit public header/source lists, symbol namespace, versioned library/SONAME and pkg-config metadata. Keep private parsers and transport state out of the ABI. Annotate ownership, arrays, callbacks, boxed values, errors, and nullable fields for GIR. Scanner success does not establish semantic correctness; exercise the resulting API or bindings when they change.

## Example: two sources, one session

`DockHttpProvider` and `DockProcessProvider` both emit `DockEvent` records into `DockSession`. A CLI prints completed records, while a TUI updates only changed blocks. Switching providers preserves a structured action/result pair with its original ID. Tests feed fixture streams split at every framing boundary and verify the same final model, one completion, and cancellation cleanup without executing a real external service.

## Verification

Test missing optional capabilities, malformed payloads, partial output followed by failure, simultaneous operations, provider switching, and release after cancellation. Use a local mock HTTP server or a fixture subprocess with fixed argv, controlled environment, and bounded lifetime. Validate exports independently of terminal width; width changes presentation, not stored content.
