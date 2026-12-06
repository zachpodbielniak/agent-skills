# Daemons, IPC, and embedded services

Read for a long-running service, a daemon/client split, or a library embedded in another process. Pair with [async contexts](async-contexts.md) and [events and persistence](events-and-persistence.md).

## Lifecycle is an API

Keep reusable service behavior in an object with explicit configure/start/stop state, owned resources, and documented restart behavior. The executable parses options, constructs the service, integrates termination signals, and runs its loop. An embedding host supplies/drives its context; a library must not call `exit()`, install process-wide signal handlers, or quit the host's loop.

Describe startup dependencies: validated configuration, private state directories, storage, service instances, listener binding, and optional background startup. Validate before destructive or externally visible effects. On failure, unwind only completed stages in reverse order. Distinguish listener readiness from completion of optional jobs; expose degraded/starting status instead of silently accepting requests that cannot work.

Keep single-writer ownership explicit when a daemon owns storage. Protect a local socket/state directory with appropriate permissions and a checked ownership/locking policy. Do not unlink another live instance's socket merely because bind failed. Resolve XDG/runtime paths once from explicit configuration, and make tests inject alternatives.

## Start slow work without freezing the service

Split a blocking lifecycle operation into:

1. **Prepare on the owning context:** validate current state, reserve an operation ID, copy immutable worker inputs, and retain resources.
2. **Execute on a worker thread:** all I/O and heavy compute run on a bounded worker, never on the serving context's thread. No access to daemon registries or UI objects; the worker uses only its copied inputs. See [main-loop offload](main-loop-offload.md).
3. **Apply on the owning context:** look up the entity by stable ID again, verify generation/state and cancellation, publish result/error, and release reservations.

The entity may have been deleted while step 2 ran. A retained pointer guarantees memory lifetime, not permission to apply a now-obsolete result. Similarly, moving a blocking call into an idle only delays the freeze; it does not make the call asynchronous.

Do not hold a global service lock across network waits. Define deadlines, concurrency limits, and queue bounds from the service's needs. A timeout should report which operation/phase failed and leave a known retryable or terminal state.

## Protocol and reusable client

Keep framing, decoding, request IDs, pending-request lookup, errors, timeouts, and connection state in a client library. CLI, GTK, and web clients should not each implement socket parsing. Bound frames and collections; validate message kind, member types, lengths, enums, and required fields before dispatch. Keep protocol version/capabilities distinct from application release strings.

Separate replies from unsolicited events, correlate replies exactly once, and settle pending requests on disconnect. A reconnect may resubscribe safely; replaying a mutation whose reply was lost needs an idempotency key/deduplication contract or an explicit unknown-outcome response. Blind reconnect retry can execute it twice.

Use Unix sockets for local-only IPC when appropriate. Network exposure changes authentication and transport requirements; reuse the project's authenticated transport rather than treating a localhost design as a remote protocol. Socket permissions are not remote authentication.

## Shutdown

Stop accepting work, mark the service stopping, cancel queued/in-flight operations, disconnect publishers, finish/abort owned durable transactions, drain necessary callbacks, and release resources in dependency order. Include a bounded failure path for workers that cannot be cancelled. Do not free worker input merely because the UI request was cancelled. Make repeated stop/dispose calls safe.

For service-manager deployment prefer foreground execution and meaningful exit status, with readiness and stop semantics matching the actual implementation. Keep development socket/port/state distinct from a live instance. Ship units/quadlets or `Containerfile` only when requested; building them does not authorize starting a live service.

## Example and proof

For `dockwatchd`, startup binds the control socket and schedules slow job preparation on a worker. A fixture endpoint accepts a connection but withholds its reply. While it waits, a heartbeat and status request must complete on the service context, and cancellation must settle the operation. Delete the job before worker completion and assert it is not recreated. This proves responsiveness and stale-result handling, which a test checking only eventual startup cannot establish.
