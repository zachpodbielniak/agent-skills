### Step 2: Derive Naming Conventions

From the project name and prefix, derive all naming forms used throughout the templates.
**All templates below use these placeholders.**

Given project name `my-tool` and prefix `MT`:

| Placeholder | Value | Usage |
|-------------|-------|-------|
| `{project}` | `my-tool` | File names, directory name, pkg-config name |
| `{project_under}` | `my_tool` | C function prefix when prefix is multi-word |
| `{prefix}` | `mt` | C function prefix (lowercase) |
| `{PREFIX}` | `MT` | Macros, type check macros, defines |
| `{Prefix}` | `Mt` | GObject type names (PascalCase) |
| `{api_version}` | `1.0` | Soname, pkg-config version |
| `{description}` | `My Tool description` | .pc file, README |
| `{deps}` | `glib-2.0 gobject-2.0 gio-2.0` | pkg-config Requires |
| `{LIB_NAME}` | `my-tool-1.0` | Library base name |
| `{INSIDE_GUARD}` | `MT_INSIDE` | Umbrella header guard |
| `{COMPILATION_DEF}` | `MT_COMPILATION` | Compilation define |
| `{GIR_NAMESPACE}` | `MyTool` | GIR namespace (PascalCase, no separator) |

---
