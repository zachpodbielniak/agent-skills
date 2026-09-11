---
name: skill-c-project
description: >
  Build or change GLib/GObject C projects: scaffold libraries/CLIs, types, boxed values, GInterfaces, properties/signals, GTest, GNU Make, GIR, plugins, and mcp-glib servers. Use for C project work.
---

# Skill: C Project

Create and extend C libraries, command-line tools, daemons, and applications in the GLib ecosystem. One discovery entry covers project scaffolding and focused changes; task references carry the detailed patterns. Use the target repository's conventions and APIs, with Clawtilla as a concrete design reference rather than a mandatory dependency.

## When to Use

- Create, scaffold, initialize, or bootstrap a **C** project, GLib library, CLI, daemon, or GObject application.
- Add or change a GObject class, final/derivable type, boxed value, GInterface/vtable, property, signal, or lifecycle method.
- Add GTest fixtures, ownership/lifecycle tests, or GNU Make test integration.
- Create or repair `config.mk`, `rules.mk`, `Makefile`, pkg-config metadata, generated headers, GIR/typelibs, or C plugin loading.
- Build an MCP server or tool provider using **mcp-glib in C**.
- Extend existing GLib/GObject C code, including asynchronous I/O and an embeddable library's main-context handling.

Generic non-C scaffolding and MCP implementations in other languages do not activate this skill. A request to port Python to crispy has its own `skill-port-to-crispy` workflow; use this skill for the resulting C type/build work when needed.

## Prerequisites

- A destination or existing C repository, its local instructions, and enough task context to choose a workflow.
- For compilation: Fedora packages `gcc`, `make`, `pkgconf-pkg-config`, and `glib2-devel`; list additional packages from [dependencies](references/dependencies.md) before building.
- The bundle is self-contained. `../clawtilla` is an optional local reference, not required for installation or invocation. The inspected patterns are summarized in [Clawtilla evidence](references/clawtilla-patterns.md).

## Instructions

### 1. Establish the change boundary

Read the target's `AGENTS.md`/`CLAUDE.md`, build files, public headers, nearby implementations, tests, and relevant `docs/*.org`. Infer namespace, library/CLI split, ABI requirements, dependencies, and error conventions from those files. Ask only for information that changes the result and cannot be inferred. Work in the project's worktree convention.

For an existing project, trace both the implementation and its callers. Add the requested capability to its existing architecture. For a new project, select library, executable, or both, and enable configuration, plugins, GUI, and containers only when needed. A request for one type or test does not initiate scaffolding or change build systems.

### 2. Load shared rules and select the task references

Read [C conventions](references/conventions.md). Then select the applicable rows; combine routes only when the task crosses their boundaries. Each index points to complete topic examples. Read the relevant steps and variants, not every file in an index.

| Requested work | Read | Expected scope |
|----------------|------|----------------|
| New C project, library, CLI, daemon, initial modules/config | [Project scaffolding](references/scaffold/index.md) | Selected project files and build/test/docs integration |
| Final/derivable GObject or boxed value, properties/signals | [Types and ownership](references/types/index.md) | Header/source, API registration, relevant callers/tests |
| GInterface, virtual contract, implementation or async interface | [Interfaces](references/interfaces/index.md) | Vtable, wrappers, implementation, contract tests |
| GTest, fixture, signal/property/boxed/interface regression | [Tests](references/tests/index.md) | Hermetic test and actual build/run targets |
| GNU Make, pkg-config, GIR, dependencies, linking | [Build systems](references/build/index.md) | Three-file build integration and generated outputs |
| C MCP server, tool schemas/handlers, transports | [MCP servers](references/mcp/index.md) | mcp-glib server integrated with the owning library |
| Main loop, GIO callbacks, libdex, cancellation, embedding | [Async and contexts](references/async-contexts.md) | Context ownership and teardown across async boundaries |
| Config schema, plugins, thin clients, reusable library design | [Clawtilla patterns](references/clawtilla-patterns.md) | Apply the relevant design without copying fleet-specific policy |

The shared rules apply to every route. The detailed examples use several real project prefixes and optional features; adapt them to the target rather than combining every example into one output. Resolve resource links relative to their containing file. Never invent dependency API names: inspect installed or vendored headers and implementations before using them.

### 3. Implement the complete integration

Use GCC with `gnu89`, GLib ownership conventions, introspection-compatible public comments, the target error domain, and the selected type contract. Keep reusable behavior in the library; CLI, GTK, web, and embedded hosts call that same behavior. Register headers, source files, types, config schema entries, and tests wherever the current build requires them. Update org documentation with the code.

For new CLI entrypoints use `GOptionContext` and include help examples, version, and AGPLv3 license output. Print the Fedora build packages; missing dependencies do not authorize host mutation. On Immutablue prefer image-build dependencies and follow the user's explicit approval requirements for temporary host changes.

### 4. Verify the actual outcome

Inspect what the project's targets do before running them. In Clawtilla, `make tests` compiles and `make test` executes; a successful build-only target is not a passed test suite. New projects must provide a real `tests` target and a documented runner. Run the checks appropriate to the change and require zero compiler/scanner warnings. Clean builds and clean tests must be ordered, never raced with `make -j clean all`.

Exercise the behavior affected: ownership/lifecycle, signal delivery, missing interface vfuncs, malformed inputs, error propagation, or cancellation. Keep ordinary tests hermetic; real network/container/desktop tests require a separate opt-in target. Verify GIR and configuration/docs generation when public API or schema changes. Report which checks ran and any missing dependency or untested integration.

## Output Format

- The requested C headers/sources, build integration, tests, and `docs/*.org` in the target repository, with no unused optional skeletons.
- A short report of behavior changed, required Fedora packages, checks performed, and any remaining limitation.
- For new projects, one coherent library/executable layout with real targets and resolved project identifiers; templates are inputs, not finished artifacts.

## Examples

| Input | Route and result |
|-------|------------------|
| “Create a GLib daemon called dockwatch that cmacs can embed.” | Scaffold + async: reusable library owning an explicit context, a thin CLI/daemon, GNU Make, hermetic GTest, org docs. No GTK dependency unless requested. |
| “Add a serializable boxed JobResult to this library.” | Types: `job-result.h/.c`, explicit copy/ref and free/unref contract, autoptr cleanup, public registration, independent-lifetime test. No new project. |
| “Add a GInterface for two trigger backends.” | Interfaces + tests: one documented contract, wrappers handling absent methods, two implementations and dispatch/error tests. |
| “The new test links fail on yaml_mapping_*.” | Build: inspect pkg-config and the archive dependency graph; correct missing libraries/order, using a link group only for a real archive cycle. |
| “Expose this library's tools over MCP.” | MCP: read the local mcp-glib API, add schemas and handlers that call the library, preserve transport/channel ownership, and test error replies. |
| “A timer never fires when this daemon is embedded.” | Async: inspect which context owns the source and which loop runs; attach to the intended context and test dispatch on a private context. |

## Constraints

- Preserve existing behavior, public ABI, and user authorization; consolidation does not authorize new external actions or unrelated redesign.
- Do not suppress warnings, install host packages, or replace the target's documented library APIs to make an example fit.
- Keep properties, signals, vfuncs, and optional subsystems tied to an actual use case.
- Do not claim every possible invocation will auto-select this skill. Its metadata and examples expose the intended routes; verify discovery in the user's installed tool and support explicit `skill-c-project` invocation.
