# Shared C conventions

Apply these across all task routes. Target instructions and the user's current requirements take precedence over reusable example choices.

## Language and style

Use GCC and `-std=gnu89`. Declare locals at block start; initialize automatic cleanup variables to `NULL` before any early exit. Use TAB indentation at four-column width, explicit types, `lowercase_snake_case` functions/variables, PascalCase types, and uppercase macros. Follow the user's multiline declaration/definition layout for new code; avoid reformatting unrelated existing code. Comments are `/* ... */`, public APIs have GTK-Doc/GIR annotations, and new files carry `SPDX-License-Identifier: AGPL-3.0-or-later`. Comments explain ownership, decisions, and failure behavior.

Build without warnings across every selected target. Fix unused parameters with `(void)param` where required by a callback signature; do not add `-Wno-*` or drop warning flags. Treat scanner warnings as failures too. Old examples are patterns to adapt and validate, not proof of a warning-free full project.

## Choose a contract deliberately

| Need | Choice |
|------|--------|
| Concrete leaf object with properties/signals and no subclass contract | Final GObject, `G_DECLARE_FINAL_TYPE` and matching definition |
| Actual specialization point with overridable behavior | Derivable/abstract GObject, documented vfuncs and private instance storage |
| Behavior shared by unrelated types | GInterface with public wrappers and implementations |
| Value/record needing copy or reference semantics in collections/signals/GIR | Boxed type with explicit copy/ref and free/unref contract |
| Plain internal data with no type-system integration need | Plain struct; do not add GObject machinery without a reason |

A concrete job object can be final; an interchangeable execution backend derivable; trigger handlers implement a GInterface; trigger events are boxed. The scaffold's extensible App is one intentional option, not a requirement that every type be derivable. For stable ABI, reserve class slots as appropriate and preserve offsets when consuming them; never reorder existing vfuncs or assume seven slots is a universal requirement.

## Ownership and lifecycle

Document transfers, nullability, collection element types, array lengths, callback scope, and error outputs. Use `g_autoptr`, `g_autofree`, `g_steal_pointer`, `g_clear_object`, and the correct boxed cleanup. Boxed values are not GObjects; do not pass them to `g_object_unref` or as a GTask source object. A copied container must either duplicate/ref elements or have no competing element destroy function.

Break object references and disconnect signals/sources in idempotent `dispose`; free remaining storage in `finalize`; chain to the parent implementations. Async work owns every object/buffer accessed after return, including cancellation and failure paths. Do not move resource release earlier than its last callback use. Read [async contexts](async-contexts.md) for loop ownership and teardown.

## The main loop never blocks

The main-loop thread dispatches callbacks and applies results. It never does I/O (file, network, IPC, subprocess, database), never waits (`g_usleep`, `_sync` calls, nested loop iteration), and never does compute-intensive work. That work runs on a worker thread with copied inputs; the completion applies the result on the loop. This applies to every callback the loop runs, including signal handlers, idles, timeouts, MCP tool handlers, HTTP routes, D-Bus methods, GTK actions, and libdex fibers on the main scheduler. Read [main-loop offload](main-loop-offload.md) before you write or change any of them.

## Public APIs and type registration

Expose public headers through the umbrella header with `_INSIDE`/`_COMPILATION` guards and `G_BEGIN_DECLS`/`G_END_DECLS`. Define the compilation macro once via the build, or protect a source-local definition with `#ifndef`; duplicate `-D` and source definitions can warn. Forward declarations, enums, boxed registrations, error domains, source lists, and GIR input lists must stay in sync with exported APIs.

Use properties where introspection, configuration, binding, or notification is needed; use signals for meaningful observable events. Define exactly when properties notify. Interface wrappers check the instance and vfunc, then either supply the documented default or return a meaningful error; an absent required method must not report success. Use the existing `GError` domain for recoverable failures. `g_return_*` guards diagnose programming errors and are not input validation for untrusted requests.

## Architecture and dependencies

Keep core behavior in a reusable library. Separate optional GUI dependencies from the headless library/daemon. Use GLib/GObject/GIO; choose libsoup for HTTP, libdex for futures when it fits, GTK for GUI, and the user's libraries where appropriate: yaml-glib, mcp-glib, orm-glib, htmx-glib, graylib. Inspect current headers, ownership annotations, and working call sites; these libraries' names do not imply their APIs. Match a project's existing GIO async contract rather than rewriting it to introduce libdex.

Use GNU Make's `config.mk`/`rules.mk`/`Makefile` pattern, Podman and `Containerfile`, and org-mode documentation. Read [dependencies](dependencies.md) before a build and [build integration](build/index.md) when changing targets. On immutable hosts, list packages and use the authorized image-build workflow; never execute a package installer merely because a scaffold mentions dependencies.
