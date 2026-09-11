---
name: skill-gtest-scaffold
description: >
  Generate GLib GTest suites with fixtures and Makefile integration. Use when creating tests, scaffolding test infrastructure, or adding coverage to GLib/GObject C projects.
---

# Skill: GTest Scaffold Generator

Generates production-quality GLib test files (`test-*.c`) with fixtures, assertions, temporary file handling, and Makefile integration. Follows the exact patterns used in bacon, libreclaw, and gst projects. All output follows gnu89 C conventions.

## When to Use

- When creating a new test file for a GLib/GObject C project
- When adding tests for an existing module or class
- When the user says "write tests", "add a test", or "scaffold test file"
- When creating a test harness for interfaces, signals, or properties

## Instructions

### 1. Gather Requirements

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Module under test** | Yes | — | What is being tested (e.g., `BaconParser`, `LcMessage`) |
| **Test type** | No | `simple` | `simple` (functions), `fixture` (setup/teardown), `gobject` (type testing) |
| **Project** | Yes | — | Which project (determines include paths, library linking) |
| **Test cases** | No | infer | Specific scenarios to test |

### 2. File Structure

Test files live in `tests/` at the project root. File naming: `test-{module-name}.c` (kebab-case).

```
project/
  src/
    core/
      my-type.c
      my-type.h
  tests/
    test-my-type.c    <-- new test file
  Makefile
```

### 3. Generate Simple Test File (No Fixtures)

For testing pure functions, enums, boxed types, and stateless operations:

```c
#include <glib.h>
#include <glib-object.h>
#include <string.h>

/* Project includes - adjust based on project structure */
#define BACON_COMPILATION
#include "../src/core/bacon-parser.h"

/* ================================================================
 * Test: /parser/tokenize-simple
 * ================================================================ */

static void
test_parser_tokenize_simple(void)
{
	BaconParser *parser;
	GPtrArray *tokens;

	parser = bacon_parser_new();
	g_assert_nonnull(parser);

	tokens = bacon_parser_tokenize(parser, "echo hello world");
	g_assert_nonnull(tokens);
	g_assert_cmpuint(tokens->len, ==, 3);
	g_assert_cmpstr(g_ptr_array_index(tokens, 0), ==, "echo");
	g_assert_cmpstr(g_ptr_array_index(tokens, 1), ==, "hello");
	g_assert_cmpstr(g_ptr_array_index(tokens, 2), ==, "world");

	g_ptr_array_unref(tokens);
	g_object_unref(parser);
}

/* ================================================================
 * Test: /parser/tokenize-empty
 * ================================================================ */

static void
test_parser_tokenize_empty(void)
{
	BaconParser *parser;
	GPtrArray *tokens;

	parser = bacon_parser_new();
	tokens = bacon_parser_tokenize(parser, "");
	g_assert_nonnull(tokens);
	g_assert_cmpuint(tokens->len, ==, 0);

	g_ptr_array_unref(tokens);
	g_object_unref(parser);
}

/* ================================================================
 * main
 * ================================================================ */

int
main(int argc, char *argv[])
{
	g_test_init(&argc, &argv, NULL);

	g_test_add_func("/parser/tokenize-simple", test_parser_tokenize_simple);
	g_test_add_func("/parser/tokenize-empty", test_parser_tokenize_empty);

	return g_test_run();
}
```

### 4. Generate Fixture-Based Test File

For tests that need shared setup/teardown (temporary files, database connections, complex state):

```c
#include <glib.h>
#include <glib-object.h>
#include <glib/gstdio.h>
#include <string.h>
#include <unistd.h>

#define BACON_COMPILATION
#include "../src/core/bacon-shell.h"
#include "../src/core/bacon-environment.h"

/* ================================================================
 * Fixture
 * ================================================================ */

static gchar *_original_dir = NULL;
static gchar *_tmpdir = NULL;

static void
setup_test_env(void)
{
	gchar *subdir;

	_original_dir = g_get_current_dir();
	_tmpdir = g_dir_make_tmp("bacon-test-XXXXXX", NULL);
	g_assert_nonnull(_tmpdir);

	/* Create directory structure for tests */
	subdir = g_build_filename(_tmpdir, "projects", NULL);
	g_mkdir_with_parents(subdir, 0755);
	g_free(subdir);
}

static void
teardown_test_env(void)
{
	gchar *cmd;

	if (_original_dir != NULL) {
		chdir(_original_dir);
		g_free(_original_dir);
		_original_dir = NULL;
	}
	if (_tmpdir != NULL) {
		cmd = g_strdup_printf("rm -rf '%s'", _tmpdir);
		system(cmd);
		g_free(cmd);
		g_free(_tmpdir);
		_tmpdir = NULL;
	}
}

/* ================================================================
 * Tests using fixture
 * ================================================================ */

static void
test_shell_working_directory(void)
{
	BaconShell *shell;

	setup_test_env();

	shell = bacon_shell_new(BACON_FLAG_NONE);
	g_assert_nonnull(shell);

	/* ... test with temporary directory ... */

	g_object_unref(shell);
	teardown_test_env();
}

int
main(int argc, char *argv[])
{
	g_test_init(&argc, &argv, NULL);

	g_test_add_func("/shell/working-directory", test_shell_working_directory);

	return g_test_run();
}
```

### 5. Generate GObject Testing Patterns


#### Testing GObject Properties

Read [testing-gobject-properties.md](references/testing-gobject-properties.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Testing GObject Signals

Read [testing-gobject-signals.md](references/testing-gobject-signals.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Testing GEnum / GFlags Types

Read [testing-genum-gflags-types.md](references/testing-genum-gflags-types.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Testing Boxed Types

Read [testing-boxed-types.md](references/testing-boxed-types.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Testing Interface Implementations

Read [testing-interface-implementations.md](references/testing-interface-implementations.md) when performing this step or using this feature; it contains the complete guidance and examples.

### 6. Advanced Patterns


#### Testing GError Handling

Read [testing-gerror-handling.md](references/testing-gerror-handling.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Conditional Test Skipping

Read [conditional-test-skipping.md](references/conditional-test-skipping.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Testing Expected Warnings

Read [testing-expected-warnings.md](references/testing-expected-warnings.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Temporary File Helper

Read [temporary-file-helper.md](references/temporary-file-helper.md) when performing this step or using this feature; it contains the complete guidance and examples.

### 7. Makefile Integration

Add to the project's `Makefile`:

```makefile
# Test sources
TEST_SRCS := \
	tests/test-parser.c \
	tests/test-shell.c \
	tests/test-my-type.c

TEST_BINS := $(patsubst tests/%.c,$(OUTDIR)/%,$(TEST_SRCS))

# Test compilation rule
$(OUTDIR)/test-%: $(OBJDIR)/tests/test-%.o $(OUTDIR)/$(LIB_SHARED_FULL)
	$(CC) -o $@ $< $(TEST_LDFLAGS)

# Test LDFLAGS
TEST_LDFLAGS := -L$(OUTDIR) -l$(LIB_NAME) $(LDFLAGS) -Wl,-rpath,$(OUTDIR)

# Run all tests
test: lib $(TEST_BINS)
	@echo "Running tests..."
	@failures=0; \
	for test in $(TEST_BINS); do \
		echo "  $$test"; \
		LD_LIBRARY_PATH=$(OUTDIR) $$test || failures=$$((failures + 1)); \
	done; \
	if [ $$failures -gt 0 ]; then \
		echo "$$failures test suite(s) failed"; \
		exit 1; \
	fi

.PHONY: test
```

### 8. Test Path Conventions

Organize test paths hierarchically:

```
/{module}/{operation}             — /parser/tokenize-simple
/{module}/{submodule}/{test}      — /message/inbound/new
/{module}/{feature}-{variant}     — /shell/cdpath-basic
/{type}/{test-description}        — /enums/channel-state
```

### 9. Assertion Quick Reference

| Assertion | Use For |
|-----------|---------|
| `g_assert_true(expr)` | Boolean conditions |
| `g_assert_false(expr)` | Negative conditions |
| `g_assert_null(ptr)` | Pointer is NULL |
| `g_assert_nonnull(ptr)` | Pointer is non-NULL |
| `g_assert_cmpint(a, op, b)` | Integer comparison (==, !=, <, >, <=, >=) |
| `g_assert_cmpuint(a, op, b)` | Unsigned integer comparison |
| `g_assert_cmpstr(a, op, b)` | String comparison |
| `g_assert_cmpfloat(a, op, b)` | Float comparison |
| `g_assert_no_error(error)` | GError is NULL |
| `g_test_skip(reason)` | Skip test with message |
| `g_test_expect_message(domain, level, pattern)` | Expect log message |
| `g_test_assert_expected_messages()` | Verify expected messages |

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
