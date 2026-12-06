# Keep the main loop free: I/O and heavy compute run on workers

**This is a hard rule, not a preference.** Read it for any code that runs a `GMainLoop`, `GApplication`, GTK, a libdex main scheduler, a daemon, an MCP server, a libsoup server, a TUI, or a library that a host embeds in its loop. Pair it with [async contexts](async-contexts.md) for context ownership.

## The rule

The main-loop thread **dispatches and applies**. It never waits. It does not do I/O, and it does not do compute-intensive work. Every callback that runs on the loop (source, signal handler, GTask completion, idle, timeout, D-Bus method handler, HTTP route, MCP tool handler, GTK action, libdex fiber on the main scheduler) must return in bounded, short time. It may only:

- validate and copy arguments, look up loop-owned state, and reserve an operation ID or generation;
- hand the work to a worker thread with copied, owned inputs;
- apply a finished result to loop-owned state, update models/widgets, and send already-built replies;
- arm/disarm sources and cancel operations.

All of the work below runs on a worker thread, never on the loop thread:

| Category | Examples that agents put on the loop by mistake |
|----------|-------------------------------------------------|
| File I/O | `g_file_get_contents`, `g_file_set_contents`, `g_file_load_contents`, `g_file_query_info`, `g_file_enumerate_children`, `fopen`/`fread`/`fgets`, `stat` over many paths, `g_key_file_load_from_file`, YAML/JSON *file* load and save, config reload in a `SIGHUP` handler |
| Network and IPC | Socket reads/writes, `soup_session_send`, `g_socket_client_connect`, `g_dbus_connection_call_sync`, `g_dbus_proxy_call_sync`, any `_sync` GIO call, DNS resolution, HTTP fetch inside a route |
| Processes | `g_spawn_sync`, `g_spawn_command_line_sync`, `g_subprocess_wait`, `g_subprocess_communicate`, `system`, `popen`, waiting on a child pipe |
| Databases and storage | SQLite/PostgreSQL queries, transactions, migrations, `fsync`, cache warm-up, log rotation, log writers that append to a file |
| Compute | Parsing or serializing large documents, compression, hashing/checksums, crypto, image/thumbnail decode, regex over large text, sorting/filtering large collections, search/index rebuilds, diffing, rendering large text off-screen |
| Waiting | `g_usleep`, `sleep`, spin/poll loops, `g_thread_join` on a busy thread, `dex_thread_wait_for`, nested `g_main_context_iteration` or a nested `GMainLoop` to "wait for" a result |

Deferring the call does not fix it. Moving a blocking call into `g_idle_add`, `g_timeout_add`, a signal handler, or a libdex fiber on the **main** scheduler still runs it on the loop thread and still freezes the loop.

"Small" or "fast" I/O is not an exception: a local file can sit on NFS, FUSE, a sleeping disk, or a full pipe; a "quick" query can wait on a lock. If it touches a file descriptor that can block, or its cost grows with input size, it goes to a worker.

## What may stay on the loop thread

- Work that is bounded and in-memory: argument validation, hash-table lookups, small string formatting, applying a parsed result, updating a `GListModel`, emitting signals.
- Framework-owned transport plumbing that the framework requires on its context: the GDK display connection, mcp-glib's transport, libsoup's listener. Application code must not add its own I/O to these callbacks. Their handlers return immediately and hand work to a worker.
- Diagnostics through `g_log`/`g_printerr` to stderr. A log *file* writer, rotation, or remote log shipping runs on a worker behind a bounded queue.

## Choose the worker mechanism

Pick one per project and follow what the target already uses. Inspect local headers before writing calls.

| Need | Mechanism | Completion path back to the loop |
|------|-----------|----------------------------------|
| One blocking operation with a result (most cases) | `GTask` + `g_task_run_in_thread()` with the plain synchronous call inside the worker | `GAsyncReadyCallback` on the context that was thread-default at `g_task_new()` |
| libdex code | Spawn the fiber on `dex_thread_pool_scheduler_get_default()` (or `dex_thread_spawn()` for a dedicated thread). **Never** do blocking work in a fiber on `dex_scheduler_get_default()`: that is the main scheduler, which runs on the loop thread | Await the returned `DexFuture` from a main-scheduler fiber, or `dex_future_then()` scheduled on the main scheduler |
| A stream of jobs with a concurrency limit | `GThreadPool` with a bounded `max_threads`, or a dedicated worker thread owning a `GAsyncQueue` | `g_main_context_invoke_full()` on the owning context with an owned result and destroy notify |
| A long-lived network service or client (sockets, protocol framing, reconnect) | A dedicated I/O thread that owns its **own** `GMainContext` and loop, pushed as thread-default on that thread; run the `_async` socket calls there | Post parsed, owned events to the main context with `g_main_context_invoke_full()` |
| MCP tool that does any I/O or compute | Register it with `mcp_server_add_deferred_tool()`; the handler retains the `McpToolCall`, starts a `GTask` worker, and returns | Worker completion on the loop calls `mcp_tool_call_return_result()`; pass `mcp_tool_call_get_cancellable()` to the worker |
| libsoup server route that does I/O | `soup_server_message_pause()`, start the worker, return | Completion sets the response and calls `soup_server_message_unpause()` |
| GTK view needing data | Worker returns plain owned data | Completion checks entity ID and view generation, then updates the model (see [GTK clients](gtk-clients.md)) |

GIO `_async` calls started on the main context (`g_file_read_async`, `g_input_stream_read_async`, `g_socket_*_async`) are not the default answer for application I/O. Their parsing, buffer handling, and per-chunk callbacks still run on the loop, and some backends run the blocking syscall on GIO's own pool where you cannot bound or cancel it predictably. Use a worker that does the whole operation, including parsing, and hands back one finished result. When an existing project already uses `_async` streams on the main context, do not add more of them. Report the existing path as a limitation and move it to a worker when you change that code path.

## Worker contract

- **Copy inputs in, hand ownership out.** The worker gets a job struct with duplicated strings, referenced immutable objects, and a `GCancellable`. It does not read or write loop-owned registries, widgets, models, or `GHashTable`s. The result is a freshly allocated value transferred back.
- **Apply on the owner.** Only the completion on the loop thread mutates shared state. It re-looks up the entity by stable ID and checks generation and cancellation before it applies the result. See prepare/execute/apply in [daemon services](daemon-services.md).
- **Bound the workers.** Set the pool size and queue limit from the service's needs. An unbounded queue moves the stall from the loop to memory.
- **Cancel and drain.** Pass the `GCancellable` into every blocking call that accepts one. At shutdown, cancel, then drain completions on the loop before freeing what workers can still touch. Never `g_thread_join()` a worker from a loop callback while it may be blocked.
- **No loop iteration on a worker.** A worker never iterates the main/default context. If a blocking dependency needs a loop, give it a private context on that worker thread.
- **Synchronous library APIs are worker APIs.** A library can export a `_sync` function for batch CLIs and workers. Document it as blocking. Loop-side callers use the `_async`/`_finish` pair, which runs the `_sync` body in a worker.

## Example: read a file without blocking the loop

The completion runs on the caller's thread-default context. The blocking `g_file_get_contents()` runs on a GIO worker thread. The same shape applies to a subprocess, database query, or a large parse: put the synchronous call in the worker body.

```c
/* SPDX-License-Identifier: AGPL-3.0-or-later */
#include <gio/gio.h>

/*
 * DockReadJob:
 *
 * Inputs copied for the worker thread. The worker owns this job and
 * never touches state that belongs to the main loop.
 */
typedef struct {
	gchar *path;
} DockReadJob;

void
dock_read_file_async(
	const gchar         *path,
	GCancellable        *cancellable,
	GAsyncReadyCallback  callback,
	gpointer             user_data
);

gchar *
dock_read_file_finish(
	GAsyncResult  *result,
	GError       **error
);

/* Release the copied inputs when the GTask is finalized. */
static void
dock_read_job_free(
	gpointer data
){
	DockReadJob *job;

	job = (DockReadJob *)data;
	g_free(job->path);
	g_free(job);
}

/*
 * dock_read_file_worker:
 *
 * Runs on a GIO worker thread. Blocking I/O is correct here and only
 * here. The result is transferred to the task; the completion callback
 * receives it on the loop thread.
 */
static void
dock_read_file_worker(
	GTask        *task,
	gpointer      source_object,
	gpointer      task_data,
	GCancellable *cancellable
){
	DockReadJob *job;
	gchar *contents;
	GError *error;

	(void)source_object;
	(void)cancellable;
	job = (DockReadJob *)task_data;
	contents = NULL;
	error = NULL;

	/* Do not start the I/O for an operation that was already cancelled. */
	if (g_task_return_error_if_cancelled(task))
		return;

	if (!g_file_get_contents(job->path, &contents, NULL, &error)) {
		g_task_return_error(task, error);
		return;
	}

	g_task_return_pointer(task, contents, g_free);
}

/**
 * dock_read_file_async:
 * @path: (type filename): the file to read
 * @cancellable: (nullable): a #GCancellable
 * @callback: (scope async): called on the thread-default main context of
 *   the caller when the read finishes
 * @user_data: (closure): data for @callback
 *
 * Reads @path on a worker thread. The calling main loop never blocks.
 */
void
dock_read_file_async(
	const gchar         *path,
	GCancellable        *cancellable,
	GAsyncReadyCallback  callback,
	gpointer             user_data
){
	g_autoptr(GTask) task = NULL;
	DockReadJob *job;

	g_return_if_fail(path != NULL);

	/* Copy every input; the caller's buffers may be gone when the worker runs. */
	job = (DockReadJob *)g_new0(DockReadJob, 1);
	job->path = g_strdup(path);

	task = g_task_new(NULL, cancellable, callback, user_data);
	g_task_set_source_tag(task, (gpointer)dock_read_file_async);
	g_task_set_task_data(task, job, dock_read_job_free);
	g_task_run_in_thread(task, dock_read_file_worker);
}

/**
 * dock_read_file_finish:
 * @result: the #GAsyncResult passed to the callback
 * @error: return location for a #GError
 *
 * Returns: (transfer full) (nullable): the file contents, or %NULL on error
 */
gchar *
dock_read_file_finish(
	GAsyncResult  *result,
	GError       **error
){
	g_return_val_if_fail(g_task_is_valid(result, NULL), NULL);

	return (gchar *)g_task_propagate_pointer(G_TASK(result), error);
}
```

## Review checklist

Before declaring loop code done, check every callback that the loop dispatches:

1. Search the changed code for blocking calls in loop callbacks: `rg -n '_sync *\(|g_file_get_contents|g_file_set_contents|g_spawn_|g_subprocess_wait|fopen|fread|fgets|g_usleep|sqlite3_step|PQexec|g_main_context_iteration'`. Every hit must be inside a worker function body or a documented `_sync` API.
2. Trace each MCP handler, HTTP route, D-Bus method, GTK action, signal handler, timer, and idle callback to its leaves. Any leaf that does I/O or size-dependent compute must cross a worker boundary first.
3. Check libdex spawns: `dex_scheduler_spawn(dex_scheduler_get_default(), ...)` or `dex_scheduler_spawn(NULL, ...)` with blocking work inside is a defect.
4. Check that no worker touches loop-owned objects, and that completion re-validates the entity and generation before it applies.

## Prove it with a responsiveness test

Every new or changed loop-facing operation that does I/O gets a test that proves the loop keeps running while the I/O is stalled. A test that checks only the eventual result does not prove this.

- Stall the dependency deterministically: a FIFO with no writer yet, a fixture socket that accepts and withholds its reply, or a fixture subprocess that waits on stdin.
- Attach a heartbeat timeout (for example 5 ms) to the loop's context and count ticks while the operation is pending. Release the stall only after several ticks.
- Assert the completion ran on the loop thread, the result is correct, and the heartbeat kept firing. Bound the whole test with a failure timeout.
- For cancellation, cancel while stalled and assert exactly one `G_IO_ERROR_CANCELLED` completion and no later callback.

The repository's `tests/c-project.sh` compiles the example above and runs this FIFO heartbeat test.
