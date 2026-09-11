# mcp workflow

Read the shared [C conventions](../conventions.md) first. Follow the steps relevant to the task; optional variants are loaded only when selected.

- [1. Gather Requirements](guide-1-gather-requirements.md)
- [2. Minimal Server (No Wrapper)](guide-2-minimal-server-no-wrapper.md)
- [3. GObject-Wrapped Server (Recommended for Complex Servers)](guide-3-gobject-wrapped-server-recommended-for-complex-servers.md)
- [4. Tool Handler Patterns](guide-4-tool-handler-patterns.md)
- [5. Build System](guide-5-build-system.md)

## Integration boundary

Inspect the target's installed/vendored mcp-glib declarations and working call sites before adapting these examples. Schemas and handlers must agree, validate malformed arguments, propagate the library's errors, and release request/result objects according to the real API. For stdio transport keep diagnostics on stderr so they cannot corrupt protocol output. Reuse the owning library's operations rather than implementing a second application in handlers. Use [async contexts](../async-contexts.md) when serving tools from an embedded loop.


Generates a complete, working MCP server skeleton using the mcp-glib library. The server communicates over stdio, registers tools with JSON Schema input definitions, and handles tool calls via GObject callbacks. All output follows gnu89 C conventions.

## When to Use

- When creating a new MCP server for AI tool integration
- When adding tool-call capabilities to a C/GLib application
- When the user says "create an MCP server", "add MCP tools", or "build a tool provider"
- When wrapping an existing C library or CLI tool as an MCP server

## Prerequisites

- `mcp-glib` library installed or available as a bundled dependency
- `pkg-config` entry: `mcp-glib-1.0`
- Depends on: `glib-2.0`, `gobject-2.0`, `gio-2.0`, `json-glib-1.0`


## Output Format

For a minimal server: single `.c` file (crispy-compatible or standalone).

For a GObject-wrapped server:
1. `src/my-mcp-server.h` — Server wrapper GObject header
2. `src/my-mcp-server.c` — Server implementation with tool registration
3. `src/main.c` — Entry point with signal handling and GMainLoop
4. `Makefile` — Build system

## Examples

**Input:** "Create an MCP server called `mcp-docker` that has tools for listing containers, starting a container, and stopping a container"

**Output:** GObject-wrapped server with:
- `handle_list_containers` — runs `docker ps` and returns output
- `handle_start_container` — takes `container_id` param, runs `docker start`
- `handle_stop_container` — takes `container_id` param, runs `docker stop`
- JSON Schema for each tool's input parameters
- Proper error handling for missing params and failed commands

## Constraints

- Never generate code that uses `//` comments
- Never use C99 variable declarations mid-block
- Always use `mcp_tool_result_new(TRUE)` for error results (not NULL)
- Always free JsonNode/JsonBuilder objects after use
- Always handle the `client-disconnected` signal to quit the main loop
- Never block the GMainLoop — use async operations for long-running work
- Always validate required parameters before using them
