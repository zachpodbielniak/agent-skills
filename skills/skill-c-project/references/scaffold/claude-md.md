#### `CLAUDE.md`

Generate project-level AI agent instructions:

````markdown
# {project} — Project Instructions

## Build

```bash
make                    # Release build
make DEBUG=1            # Debug build
make DEBUG=1 ASAN=1     # AddressSanitizer
make test               # Run tests
make show-config        # Show build configuration
make check-deps         # Verify dependencies
make print-deps       # Print required Fedora packages
```

## Code Style

- C standard: `-std=gnu89` (K&R-compatible)
- Comments: `/* */` only — never `//`
- Indentation: TAB (4-space width)
- Naming: `{Prefix}PascalCase` for types, `{prefix}_snake_case()` for functions, `{PREFIX}_UPPER_CASE` for macros
- Memory: use `g_autoptr()`, `g_steal_pointer()` — avoid manual ref/unref where possible
- Headers: include only `<{project}.h>` — individual headers have `{PREFIX}_INSIDE` guards
- GObject Introspection: all public API must have GTK-Doc comments with transfer/nullable annotations

## Key Files

- `src/{project}.h` — Umbrella header (include only this)
- `src/{project}-types.h` — Forward declarations
- `src/{project}-error.h` — Error domain and codes
- `src/core/{project}-app.h` — Main application type
- `config.mk` — Build configuration
- `rules.mk` — Build rules
- `Makefile` — Build orchestration

## Testing

- Framework: GLib GTest (`g_test_*`)
- Test files: `tests/test-*.c`
- Run: `make test` or `LD_LIBRARY_PATH=build/debug ./build/debug/test-app`
````
