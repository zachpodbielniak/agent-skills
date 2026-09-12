# types workflow

Read the shared [C conventions](../conventions.md) first. Follow the steps relevant to the task; optional variants are loaded only when selected.

- [1. Gather Requirements](guide-1-gather-requirements.md)
- [2. Derive Naming](guide-2-derive-naming.md)
- [3. Generate Header File](guide-3-generate-header-file.md)
- [4. Generate Source File](guide-4-generate-source-file.md)
- [5. Code Style Rules](guide-5-code-style-rules.md)


Generates complete, production-quality GObject type boilerplate for header and source files. Supports final types (no subclassing), derivable types (abstract base classes), and boxed types (opaque structs without GObject overhead). All output follows gnu89 C, GCC-only conventions with `/* */` comments and TAB indentation.

## When to Use

- When creating a new GObject-based class (.h + .c pair)
- When adding a new type to an existing GLib/GObject project
- When the user says "create a new GObject type", "add a class", or "new type"
- When scaffolding a component that needs properties, signals, or private data


## Output Format

Two files per type:

1. `{prefix}-{name}.h` — Header with type declaration, public API prototypes
2. `{prefix}-{name}.c` — Source with type definition, private struct, implementation

Files are placed alongside existing source files in the project's `src/` directory (or appropriate subdirectory).

## Examples

**Input:** "Create a final GObject type called DemoRenderer in the DEMO namespace that has a `width` and `height` property and a `frame-ready` signal"

**Output:** `demo-renderer.h` + `demo-renderer.c` with:
- `G_DECLARE_FINAL_TYPE(DemoRenderer, demo_renderer, DEMO, RENDERER, GObject)`
- `G_DEFINE_FINAL_TYPE_WITH_PRIVATE(DemoRenderer, demo_renderer, G_TYPE_OBJECT)`
- Properties: `width` (uint), `height` (uint) with get/set
- Signal: `frame-ready` with `G_SIGNAL_RUN_LAST`
- `demo_renderer_new()` constructor
- `demo_renderer_finalize()` cleanup

## Constraints

- Never generate code that uses `//` comments
- Never use C99 variable declarations mid-block
- Define the compilation guard once via the build or a protected source-local definition.
- Never put private struct fields in the header for final types
- Never omit `G_BEGIN_DECLS` / `G_END_DECLS` in headers
- Never skip `g_return_val_if_fail` preconditions on public API
