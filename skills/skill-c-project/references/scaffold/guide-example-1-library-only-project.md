### Example 1: Library-only project

**Input:** "Create a new GObject library called `libhyacinth` with prefix `HY`, API version 1.0,
depends on glib-2.0 and gobject-2.0, no modules, no config system."

**Parameters:**
- Project name: `libhyacinth`
- Prefix: `HY` / `Hy` / `hy`
- Build mode: `library`
- API version: `1.0`
- Deps: `glib-2.0 gobject-2.0`
- Modules: no
- Config: no

**Result:** Creates a project with `libhyacinth-1.0.so`, `libhyacinth-1.0.a`,
`libhyacinth-1.0.pc`, umbrella header `libhyacinth.h`, one `HyApp` type in
`src/core/`, and a test file. No `main.c`, no `deps/`, no `data/`.
