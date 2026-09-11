# build workflow

Read the shared [C conventions](../conventions.md) first. Follow the steps relevant to the task; optional variants are loaded only when selected.

- [1. Gather Requirements](guide-1-gather-requirements.md)
- [2. Generate config.mk](guide-2-generate-config-mk.md)
- [3. Generate rules.mk](guide-3-generate-rules-mk.md)
- [4. Generate Makefile](guide-4-generate-makefile.md)
- [5. Module Makefile Template](guide-5-module-makefile-template.md)
- [6. Conditional Feature Pattern](guide-6-conditional-feature-pattern.md)

## Integration details from Clawtilla

Read [Clawtilla build evidence](../clawtilla-patterns.md) when changing static linking, generated headers, scanner flags, or test targets. Version headers depend on both the `.in` file and `config.mk`. Do not feed general compiler flags to g-ir-scanner. Include dependency GIR search paths in both scanner and compiler commands. Run clean and build steps sequentially; preserve debug/release and sanitizer flag tracking.


Generates the exact three-file Makefile pattern used in bacon, libreclaw, and gst: `config.mk` (project configuration and compiler flags), `rules.mk` (generic compilation and installation rules), and `Makefile` (source lists and high-level targets). All output uses GNU Make and GCC with pkg-config integration.

## When to Use

- When creating a new GLib/GObject C project from scratch
- When the user says "create a build system", "add a Makefile", or "set up the project"
- When migrating a single-file Makefile to the three-file pattern
- When adding library, test, or module build support to an existing project


## Output Format

Three files at the project root:

1. `config.mk` — Project configuration, flags, dependency detection
2. `rules.mk` — Generic compilation rules, installation targets
3. `Makefile` — Source lists, high-level targets, module/test orchestration

Optionally:
- `modules/{name}/Makefile` — Per-module build file
- `{project}.pc.in` — pkg-config template
- `src/{project}-version.h.in` — Version header template

## Examples

**Input:** "Create a build system for a new GLib project called `my-tool` that builds a shared library and executable, depends on glib-2.0, gobject-2.0, and json-glib-1.0, and has a test suite"

**Output:**
- `config.mk` with `DEPS_REQUIRED := glib-2.0 gobject-2.0 json-glib-1.0`
- `rules.mk` with compilation rules for `src/`, `src/core/`, `tests/`
- `Makefile` with `LIB_SRCS`, `MAIN_SRC`, `TEST_SRCS`, targets for `all`, `lib`, `my-tool`, `test`

## Constraints

- Never use wildcards for source file lists (`$(wildcard src/*.c)`) — always explicit lists
- Never hardcode absolute paths in config.mk — use `$(CURDIR)` or relative paths
- Never omit `-fPIC` for library compilation
- Never skip the soname/symlink creation for shared libraries
- Always use `$(DESTDIR)` prefix in installation targets (for packaging)
- Always auto-detect lib vs lib64 for LIBDIR
- Always use `-MMD -MP` for dependency tracking
- Always provide `clean` and `clean-all` targets
