# Async work and main contexts

Use for GIO callbacks, libdex futures, timers, worker threads, embedded libraries, and shutdown. The owner of an operation must know which context runs its completion and which resources it retains.

## Context is part of the API

A reusable library can be embedded in a host with a private `GMainContext`; the global default loop may never run. Document whether the API takes a context, captures the thread-default context at construction, or uses a specified host context. Hold the required reference and preserve it through failure and shutdown paths.

`g_timeout_add*` and `g_idle_add` attach to the global default context. Pushing a thread-default context does not redirect them. For a private context create a source, set its callback/data destroy notify, and attach it explicitly with `g_source_attach(source, context)`. Manage cancellation against that source/context rather than assuming a global-default source id is sufficient.

GTask and many GIO async operations capture the thread-default context when started. Dispatching a source attached to a context does not itself push that context as thread-default. Establish the intended thread-default around async initiation where required, balance push/pop, and follow the target's context helper APIs. Do not push a context that another thread owns.

## Lifetimes and errors

GTask's source object must be a GObject or `NULL`; put boxed/plain state in task data with a suitable destroy notify. Every completion path must return its result/error exactly once and retain referenced buffers and objects until completion. Use per-request state instead of storing request-local data on a shared SoupSession.

Choose nonblocking GIO/libdex operations for a loop serving clients. If a blocking dependency must run on a worker, give any nested event loop its own context. Never iterate the caller's GUI/global context from that worker. Retain and cancel operations deliberately; join worker threads before freeing the resources they access.

For libdex, inspect the installed/vendored future API and local usage before adapting an example. Preserve cancellation and completion semantics at boundaries between libdex and GIO; an `_async` suffix alone does not establish either ownership or scheduling behavior.

## Test the context contract

Use a private context and a bounded timeout. Verify that the intended callback fires when only that context is iterated, unrelated caller-context callbacks do not run on a worker, cancellation completes once, and shutdown disconnects sources/signals without later callbacks touching freed state. Test both success and early failure. Drain required shutdown completions before evaluating leaks; a stopped socket service may still have pending completion callbacks.

## Local evidence

Clawtilla's `CLAUDE.md` sections “GLib and GObject” and “The Dependency Libraries” distinguish default-context timer helpers from thread-default GIO operations. `src/agent/clawt-agent.c` disconnects runtime signals during disposal. These observations motivate explicit context/lifetime handling; the target project's own API remains authoritative.
