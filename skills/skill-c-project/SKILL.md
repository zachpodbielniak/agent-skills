---
name: skill-c-project
description: >
  Write, edit, or review any C/GLib code: libraries, CLIs, daemons, GTK, web, MCP, GObject types, GMainLoop callbacks, async I/O, worker threads, Make, GTest. Use for any .c/.h change.
---

# Skill: C Project

## Description

Create and extend C libraries, command-line and terminal interfaces, daemons, GTK clients, web applications, and modular graphical systems in the GLib ecosystem. Keep reusable operations in a core library, derive repeated surfaces from shared contracts/metadata, and isolate transport and presentation. This bundle abstracts working implementation patterns into self-contained principles and task references; no example repository is required.

## When to Use

- Write, edit, fix, or review any `.c`/`.h` file in a GLib/GObject codebase, however small the change.
- Write or change anything a main loop dispatches: `GMainLoop`/`GApplication` callbacks, signal handlers, idles, timeouts, GIO async, libdex fibers, worker threads, or code that blocks or does I/O.
- Create, scaffold, initialize, or bootstrap a **C** project, GLib library, CLI, daemon, or GObject application.
- Add or change a GObject class, final/derivable type, boxed value, GInterface/vtable, property, signal, or lifecycle method.
- Add GTest fixtures, ownership/lifecycle tests, or GNU Make test integration.
- Create or repair `config.mk`, `rules.mk`, `Makefile`, pkg-config metadata, generated headers, GIR/typelibs, or C plugin loading.
- Build an MCP server or tool provider using **mcp-glib in C**.
- Extend existing GLib/GObject C code, including asynchronous I/O and an embeddable library's main-context handling.
- Build CLI/TUI session controllers, GTK pages, C HTTP/HTMX interfaces, metadata-driven records, daemon IPC/events, or interchangeable graphical backends.

Generic non-C scaffolding and MCP implementations in other languages do not activate this skill. A request to port Python to crispy has its own `skill-port-to-crispy` workflow; use this skill for the resulting C type/build work when needed.

## Prerequisites

- A destination or existing C repository, its local instructions, and enough task context to choose a workflow.
- For compilation: Fedora packages `gcc`, `make`, `pkgconf-pkg-config`, and `glib2-devel`; list additional packages from [dependencies](references/dependencies.md) before building.
- The bundle is self-contained; load only the references needed for the selected work. Named dependencies are API choices to inspect, not assumed installed packages.

## Instructions

### 1. Establish the change boundary

Read the target's `AGENTS.md` (or, only when no `AGENTS.md` exists, a legacy `CLAUDE.md`), build files, public headers, nearby implementations, tests, and relevant `docs/*.org`. Infer namespace, library/CLI split, ABI requirements, dependencies, and error conventions from those files. Ask only for information that changes the result and cannot be inferred. Work in the project's worktree convention.

For an existing project, trace both the implementation and its callers. Add the requested capability to its existing architecture. For a new project, select library, executable, or both, and enable configuration, plugins, GUI, and containers only when needed. A request for one type or test does not initiate scaffolding or change build systems.

### 2. Load shared rules and select the task references

Read [C conventions](references/conventions.md). If the code runs or is embedded in an event loop (GMainLoop, GApplication, GTK, daemon, MCP or HTTP server, TUI, libdex), also read [main-loop offload](references/main-loop-offload.md): it is mandatory, not optional. For a new application, new frontend, or architecture change also read [architecture](references/architecture.md). Then select applicable rows; combine routes only when the task crosses their boundaries. Topic guides give decision rules, integration steps, examples, and failure tests; the existing type/build indexes supply detailed C examples. Read relevant variants, not the entire bundle.

| Requested work | Read | Expected scope |
|----------------|------|----------------|
| New C project, library, CLI, daemon, initial modules/config | [Project scaffolding](references/scaffold/index.md) | Selected project files and build/test/docs integration |
| Final/derivable GObject or boxed value, properties/signals | [Types and ownership](references/types/index.md) | Header/source, API registration, relevant callers/tests |
| GInterface, virtual contract, implementation or async interface | [Interfaces](references/interfaces/index.md) | Vtable, wrappers, implementation, contract tests |
| GTest, fixture, signal/property/boxed/interface regression | [Tests](references/tests/index.md) | Hermetic test and actual build/run targets |
| GNU Make, pkg-config, GIR, dependencies, linking | [Build systems](references/build/index.md) | Three-file build integration and generated outputs |
| C MCP server, tool schemas/handlers, transports | [MCP servers](references/mcp/index.md) | mcp-glib server integrated with the owning library |
| Any code dispatched by a main loop: handlers, callbacks, I/O, heavy compute | [Main-loop offload](references/main-loop-offload.md) | I/O and compute on workers; the loop only dispatches and applies |
| Main loop, GIO callbacks, libdex, cancellation, embedding | [Async and contexts](references/async-contexts.md) | Context ownership and teardown across async boundaries |
| Library/provider adapters, canonical sessions and models | [Libraries and adapters](references/libraries-and-adapters.md) | One typed operation/event model shared by consumers |
| Commands, piping, streaming terminal UI, session reset | [CLI and TUI](references/cli-tui.md) | Thin terminal clients with reliable cancellation and cleanup |
| Daemon startup/shutdown, IPC, embedded service | [Daemon services](references/daemon-services.md) | Responsive lifecycle and reusable protocol/client API |
| Event replay, reconnect, durable logs and caches | [Events and persistence](references/events-and-persistence.md) | Explicit completeness, resync, and durable-write semantics |
| GTK windows/pages, model binding, async refresh | [GTK clients](references/gtk-clients.md) | Private frontend structure and coherent presentation state |
| C web/HTMX pages, HTTP API, daemon web client | [Web applications](references/web-applications.md) | Shared route pipeline and server-rendered views |
| Entity fields, generated CRUD, queries, migrations | [Data models](references/data-models.md) | Semantic metadata and a common write boundary |
| Feature switches, GModule loading, typed hooks | [Modules and plugins](references/modules-and-plugins.md) | Registry/dependency resolution, deterministic dispatch, code lifetime |
| Window/view/rendering implementations, portable input | [Backends](references/backends.md) | Native code at the edge, common geometry/input contracts |
| YAML/C config, schemas, generation, reload | [Configuration](references/configuration.md) | One source of truth and validated state transitions |
| Choosing build/test coverage across these routes | [Verification](references/verification.md) | Real execution, consumer isolation, and relevant failure tests |

The shared rules apply to every route. Detailed code examples use illustrative prefixes and optional features; adapt them to the target rather than combining every example into one output. Resolve links relative to their containing file. Never invent dependency API names: inspect installed or vendored headers and working callers before using them. An architectural procedure is not a claim that a framework exposes an API with that spelling.

### 3. Implement the complete integration

Use GCC with `gnu89`, GLib ownership conventions, introspection-compatible public comments, the target error domain, and the selected type contract. Keep reusable behavior in the library; CLI, GTK, web, and embedded hosts call that same behavior. Register headers, source files, types, config schema entries, and tests wherever the current build requires them. Update org documentation with the code.

**Project agent instructions live in `AGENTS.md`.** A new repository gets `AGENTS.md`, never a `CLAUDE.md` with content; at most a one-line `CLAUDE.md` shim containing `@AGENTS.md` for tools that read only that name. Every `AGENTS.md` you generate carries the Event Loop section from [AGENTS.md](references/scaffold/agents-md.md). When you work on an existing project that runs or embeds a main loop and its agent instructions lack that rule, add the section in the same change: to `AGENTS.md` if it exists, otherwise to the legacy `CLAUDE.md` (do not migrate a legacy file unless asked).

Follow the target's versioning policy. New projects get the git-tag policy in [AGENTS.md](references/scaffold/agents-md.md): version in `config.mk`, the scaffold tagged `v0.0.1`, and every landing on master that changes the build bumps micro (major feature or compatibility break: minor; major only with user approval), annotated tag `v<MAJOR>.<MINOR>.<MICRO>` on the bumping commit, pushed with the tag.

**Never block the main loop.** The main-loop thread only dispatches callbacks and applies finished results. File, network, IPC, subprocess, and database I/O, waiting, and compute-intensive work (large parses, hashing, compression, big sorts) run on a worker thread: `GTask` + `g_task_run_in_thread()`, a libdex thread-pool scheduler, a bounded `GThreadPool`, or a dedicated I/O thread with its own context. This includes "fast" local file reads, config loads in signal handlers, MCP tool handlers, HTTP routes, and libdex fibers on the main scheduler. Moving a blocking call into an idle or timeout does not fix it. Follow [main-loop offload](references/main-loop-offload.md) and add its responsiveness test.

For work crossing surfaces, trace one complete operation through each affected entrypoint to its shared owner. Keep typed data and validation consistent, preserve explicit context/lifetime across async boundaries, and update feature registries/metadata once. Enable optional subsystems only for an actual requirement; a full-stack pattern does not expand a one-file fix into a redesign.

For new CLI entrypoints use `GOptionContext` and include help examples, version, and AGPLv3 license output. Print the Fedora build packages; missing dependencies do not authorize host mutation. On Immutablue prefer image-build dependencies and follow the user's explicit approval requirements for temporary host changes.

### 4. Verify the actual outcome

Read the relevant [verification](references/verification.md) matrix and inspect what the project's targets actually do. Some use `make tests` to compile and `make test` to execute; a successful build-only target is not a passed suite. New projects provide `make tests` that builds and runs the hermetic suite, optionally through a documented alias. Require zero compiler/scanner warnings. Clean and build steps must be ordered, never raced with `make -j clean all`.

For loop-dispatched I/O, run the heartbeat responsiveness test from [main-loop offload](references/main-loop-offload.md) with the dependency stalled; an eventual-result test does not prove the loop stayed free. Exercise the behavior affected: ownership/lifecycle, signal delivery, missing interface vfuncs, malformed inputs, error propagation, or cancellation. Keep ordinary tests hermetic; real network/container/desktop tests require a separate opt-in target. Verify GIR and configuration/docs generation when public API or schema changes. Report which checks ran and any missing dependency or untested integration.

## Output Format

- The requested C headers/sources, build integration, tests, and `docs/*.org` in the target repository, with no unused optional skeletons.
- A short report of behavior changed, required Fedora packages, checks performed, and any remaining limitation.
- `AGENTS.md` (not `CLAUDE.md`) for new projects, with the Event Loop section; for existing loop-driven projects missing it, that section added to their agent instructions.
- For new projects, one coherent library/executable layout with real targets and resolved project identifiers; templates are inputs, not finished artifacts.

## Examples

| Input | Route and result |
|-------|------------------|
| “Create a GLib daemon called dockwatch that cmacs can embed.” | Scaffold + async: reusable library owning an explicit context, a thin CLI/daemon, GNU Make, hermetic GTest, org docs. No GTK dependency unless requested. |
| “Add a serializable boxed JobResult to this library.” | Types: `job-result.h/.c`, explicit copy/ref and free/unref contract, autoptr cleanup, public registration, independent-lifetime test. No new project. |
| “Add a GInterface for two trigger backends.” | Interfaces + tests: one documented contract, wrappers handling absent methods, two implementations and dispatch/error tests. |
| “The new test links fail on yaml_mapping_*.” | Build: inspect pkg-config and the archive dependency graph; correct missing libraries/order, using a link group only for a real archive cycle. |
| “Expose this library's tools over MCP.” | MCP: read the local mcp-glib API, add schemas and handlers that call the library, preserve transport/channel ownership, and test error replies. |
| “The UI freezes while the daemon loads its job list.” | Main-loop offload: move the load and parse into a `GTask` worker with copied inputs, apply the result on the loop after a generation check, add a stalled-FIFO heartbeat test. |
| “A timer never fires when this daemon is embedded.” | Async: inspect which context owns the source and which loop runs; attach to the intended context and test dispatch on a private context. |
| “Add a TUI next to the batch CLI.” | Library + CLI/TUI: share the operation controller/model, separate terminal state, test piping and reset with late completion. |
| “Add GTK and web controls for background jobs.” | Architecture + daemon + GTK + web + events: one service/client API, independent frontend dependencies, responsive startup and explicit reconnect resync. |
| “Add a multiline field to generated CRUD.” | Data models + web: preserve semantic kind/order through metadata, regenerate affected surfaces, test serialization and conflict behavior. |
| “Add an optional overlay on two rendering backends.” | Modules + backends: typed hook and render ops, configuration/discovery integration, headless dispatch tests plus selected native smoke tests. |

## Constraints

- Preserve existing behavior, public ABI, and user authorization; consolidation does not authorize new external actions or unrelated redesign.
- Never put I/O, waiting, or compute-intensive work on the main-loop thread, whatever its expected size or speed. Use a worker thread and apply the result on the loop.
- Do not suppress warnings, install host packages, or replace the target's documented library APIs to make an example fit.
- Keep properties, signals, vfuncs, and optional subsystems tied to an actual use case.
- Do not claim every possible invocation will auto-select this skill. Its metadata and examples expose the intended routes; verify discovery in the user's installed tool and support explicit `skill-c-project` invocation.
