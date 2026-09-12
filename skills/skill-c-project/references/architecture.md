# Architecture: one core, multiple surfaces

Read when selecting project boundaries, adding a frontend, or splitting a growing implementation. The principles below are abstractions from working libraries, interactive clients, full-stack services, and modular graphical applications; they do not require those source repositories.

## Choose the smallest useful composition

| Product shape | Owns reusable behavior | Thin outer layer | Do not introduce by default |
|---------------|------------------------|------------------|-----------------------------|
| Library | Typed API, adapters, models | Examples and optional CLI | Process singleton, GUI initialization |
| CLI/TUI | Operation/session controller and observable model | Parsing, terminal input, presentation | Separate business rules in each binary |
| Daemon with clients | Services, storage, operation state | Daemon bootstrap; IPC/HTTP clients | A second database writer in the client |
| C web application | Models, registry, repository, services | HTTP routing and HTML rendering | Handwritten CRUD for every regular entity |
| Modular graphical app | Application model, backend contracts, hook manager | Native windows/renderers and entrypoint | Native toolkit types throughout the core |

Dependency direction is from adapters and composition toward contracts and domain types. A useful graph is `clients -> client API -> transport -> service -> repository/model`; an in-process host can call the service directly. Only the composition root knows all concrete implementations. Do not make every low-level object include an application-wide private header to obtain unrelated services.

## Organize by cohesive responsibility

For a growing application, adapt this layout; create only the selected parts:

```text
src/
  project.h, project-types.h, project-error.h
  model/, boxed/, interfaces/     typed data and contracts
  config/                        schema and loading
  storage/                       persistence and query boundary
  service/                       reusable operations
  core/                          composition and lifecycle
  ipc/                           protocol and reusable client
  module/                        extension lifecycle and dispatch
  backend/                       concrete platform adapters
clients/
  cli/, tui/, gtk/, web/          presentation and entrypoints
modules/                         optional feature implementations
data/                            resources and generated defaults
tests/                           contract and integration tests
docs/                            org documentation
```

An existing `bin/`, `src/web/`, or per-feature layout is equally usable. Select directories from dependency boundaries, not a mandated number of files. Keep helpers used by one file `static`. When one object's implementation grows, split cohesive operations into sibling `.c` files and a subsystem-private header; keep its instance layout private to that subsystem and out of installed headers/GIR. Splitting a file does not require inventing several new public objects.

## Define an operation once

For each operation specify input, result, errors, cancellation, authorization context if needed, durable effects, and emitted events. Put validation and state transitions where every writer passes. A command parser, button callback, REST route, and MCP tool translate into that same operation; they may have different presentation and authority, but cannot bypass its invariants.

Use an observable model for state that multiple views consume. Translate external protocols into typed events, fold those events into a canonical model, and render that model. Screen text and HTML are outputs, never the canonical history from which another frontend reconstructs state. Cap transient queues and distinguish durable records from bounded replay caches.

## Separate capability from policy

A backend advertises supported operations; configuration chooses what is enabled; a request's authority determines what it may do. These are three different checks. Missing rendering support may have a documented fallback, while an absent verification method must refuse. Never turn a product's historical default, approval policy, fleet topology, or backend selection into a universal library rule.

Load optional dependencies only for consumers needing them. A CLI that talks HTTP should not need a database development package or GTK just because the server and desktop client live in the same repository. Build isolation is stronger evidence of layering than directory names.

## Example: add a desktop client to a service

For `dockwatch`, keep `DockService` and `DockJob` in the library, expose `DockClient` for remote operations, and put `DockWindow` plus page helpers under `clients/gtk/`. The window submits a typed start request and observes job updates. Closing it disconnects presentation callbacks and cancels its requests; it does not destroy the daemon's jobs. Verify a CLI-only build and a GUI-close-during-request test.

## Review the boundary

Trace a real write from two entrypoints to the same invariant-enforcing function. Check public headers for presentation-only includes. Build a minimal consumer independently. Explain any remaining upward dependency and keep unavoidable composition in one place. See [libraries and adapters](libraries-and-adapters.md), [daemon services](daemon-services.md), and [verification](verification.md) for the selected shape.
