# tests workflow

Read the shared [C conventions](../conventions.md) first. Follow the steps relevant to the task; optional variants are loaded only when selected.

- [1. Gather Requirements](guide-1-gather-requirements.md)
- [2. File Structure](guide-2-file-structure.md)
- [3. Generate Simple Test File (No Fixtures)](guide-3-generate-simple-test-file-no-fixtures.md)
- [4. Generate Fixture-Based Test File](guide-4-generate-fixture-based-test-file.md)
- [5. Generate GObject Testing Patterns](guide-5-generate-gobject-testing-patterns.md)
- [6. Advanced Patterns](guide-6-advanced-patterns.md)
- [7. Makefile Integration](guide-7-makefile-integration.md)
- [8. Test Path Conventions](guide-8-test-path-conventions.md)
- [9. Assertion Quick Reference](guide-9-assertion-quick-reference.md)

## Isolation and coverage

Use a private temporary root; set state, workspace, socket, and XDG paths before APIs cache defaults. Ordinary tests must not create real user state or silently depend on network, containers, libvirt, or a compositor. Test cleanup after successful runs and preserve useful failure evidence. Verify a nonempty intended set of test binaries actually ran. See [Clawtilla test evidence](../clawtilla-patterns.md) and [async context tests](../async-contexts.md) when applicable.


Generates production-quality GLib test files (`test-*.c`) with fixtures, assertions, temporary file handling, and Makefile integration. Follows the exact patterns used in bacon, libreclaw, and gst projects. All output follows gnu89 C conventions.

## When to Use

- When creating a new test file for a GLib/GObject C project
- When adding tests for an existing module or class
- When the user says "write tests", "add a test", or "scaffold test file"
- When creating a test harness for interfaces, signals, or properties


## Output Format

1. `tests/test-{module}.c` — Complete test source file
2. Additions to `Makefile` — New test source in `TEST_SRCS` list

## Examples

**Input:** "Create tests for BaconEnvironment covering set, get, unset, and export"

**Output:** `tests/test-environment.c` with:
- `test_environment_set_get` — set a variable, verify get returns it
- `test_environment_unset` — set then unset, verify get returns NULL
- `test_environment_export` — export a variable, verify it appears in exported list
- `test_environment_overwrite` — set same variable twice, verify latest value
- `test_environment_null_handling` — verify NULL key/value handling
- Proper main() with `g_test_init` and `g_test_run`

## Constraints

- Never generate code that uses `//` comments
- Never use C99 variable declarations mid-block
- Always clean up GObject instances with `g_object_unref`
- Always clean up boxed types with their `_free` function
- Always free GError with `g_error_free` after checking
- Always clean up temporary files and directories
- Never leave dangling pointers or leaked memory in tests
