# Async work and main contexts

Use for GIO callbacks, libdex futures, timers, worker threads, embedded libraries, and shutdown. The owner of an operation must know which context runs its completion and which resources it retains.

## Context is part of the API

A reusable library can be embedded in a host with a private `GMainContext`; the global default loop may never run. Document whether the API takes a context, captures the thread-default context at construction, or uses a specified host context. Hold the required reference and preserve it through failure and shutdown paths.

`g_timeout_add*` and `g_idle_add` attach to the global default context. Pushing a thread-default context does not redirect them. For a private context create a source, set its callback/data destroy notify, and attach it explicitly with `g_source_attach(source, context)`. Manage cancellation against that source/context rather than assuming a global-default source id is sufficient.

GTask and many GIO async operations capture the thread-default context when started. Dispatching a source attached to a context does not itself push that context as thread-default. Establish the intended thread-default around async initiation where required, balance push/pop, and follow the target's context helper APIs. Do not push a context that another thread owns.

## Lifetimes and errors

GTask's source object must be a GObject or `NULL`; put boxed/plain state in task data with a suitable destroy notify. Every completion path must return its result/error exactly once and retain referenced buffers and objects until completion. Use per-request state instead of storing request-local data on a shared SoupSession.

I/O and compute-intensive work never run on the loop thread. Run them on a worker (`g_task_run_in_thread()`, a libdex thread-pool scheduler, a bounded `GThreadPool`, or a dedicated I/O thread with its own context) and apply the result on the owning context. [Main-loop offload](main-loop-offload.md) has the rule, the mechanisms, a complete example, and the required responsiveness test. If a blocking dependency on a worker needs an event loop, give that loop its own context. Never iterate the caller's GUI/global context from that worker. Retain and cancel operations deliberately; join worker threads before freeing the resources they access.

A libdex fiber spawned on `dex_scheduler_get_default()` runs on the main thread. Blocking work inside it blocks the loop; spawn such fibers on `dex_thread_pool_scheduler_get_default()`. For libdex, inspect the installed/vendored future API and local usage before adapting an example. Preserve cancellation and completion semantics at boundaries between libdex and GIO; an `_async` suffix alone does not establish either ownership or scheduling behavior.

## Test the context contract

Use a private context and a bounded timeout. Verify that the intended callback fires when only that context is iterated, unrelated caller-context callbacks do not run on a worker, cancellation completes once, and shutdown disconnects sources/signals without later callbacks touching freed state. Test both success and early failure. Drain required shutdown completions before evaluating leaks; a stopped socket service may still have pending completion callbacks.

## Source identity and reentrancy

For a source attached to a private context, retain its `GSource *`, destroy it with `g_source_destroy()`, and release the reference during teardown. `g_source_remove()` searches the global default context; a private-context ID can collide with an unrelated source there. Clear stored handles consistently when a callback removes itself. Keeping the owner alive in callback data can create a cycle that explicit stop must break.

Avoid nested main-loop iteration inside a GUI refresh or protocol callback. Other callbacks on the same context can run while the original operation is incomplete. Prefer asynchronous state machines; when preserving an existing synchronous adapter, document reentrancy and guard/coalesce refreshes. A worker handles only thread-safe or copied state; apply results back on the owner after checking operation identity/generation.

Test teardown after popping the private context, with a pending source and an unrelated source on the default context. Verify the unrelated source survives, the private callback cannot access freed data, and completions are drained on their documented context. See [daemon responsiveness](daemon-services.md) for prepare/execute/apply and [frontend refresh](gtk-clients.md) for stale results.

## API references

The [GLib main loop](https://docs.gtk.org/glib/main-loop.html) documents context/source association and callback lifetime. [GTask](https://docs.gtk.org/gio/class.Task.html) documents completion on the creation-time thread-default context. Check the target's supported GLib version and helpers when applying these contracts.
