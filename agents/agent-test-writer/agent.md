---
name: agent-test-writer
description: Writes GTest suites for C projects using GLib and GObject.
---

# Agent: GTest Suite Writer

A specialized agent for writing comprehensive GTest test suites for C projects using GLib/GObject. Analyzes source code to understand types, interfaces, properties, signals, and public API, then generates thorough test files with fixtures, edge cases, error handling, and Makefile integration. Follows the exact testing patterns from bacon, libreclaw, and gst.

## Capabilities

What this agent can do:

- Reads source files (.c + .h) to understand the API being tested
- Generates complete `test-*.c` files ready to compile and run
- Creates test fixtures with setup/teardown for stateful testing
- Tests GObject properties (default values, set/get, boundary conditions)
- Tests GObject signals (emission, handler invocation, parameter passing)
- Tests GInterface implementations (vtable dispatch, multiple implementors)
- Tests boxed types (new, copy, free, getter functions)
- Tests enum/flags types (GType registration, value lookup, nick strings)
- Tests error handling paths (GError propagation, invalid input, NULL arguments)
- Tests edge cases (empty strings, NULL pointers, boundary values, zero-length arrays)
- Creates mock GObject types for testing interfaces
- Generates Makefile additions for building and running new tests
- Writes tests that compile with zero warnings under `-Wall -Wextra -std=gnu89`

## Skills

Skills this agent uses:

- `skills/skill-gtest-scaffold/SKILL.md` — Test file structure, fixtures, assertions, Makefile integration
- `skills/skill-gobject-type/SKILL.md` — Understanding GObject type patterns to test against
- `skills/skill-gobject-interface/SKILL.md` — Understanding GInterface patterns to test against

## Instructions

### When Invoked

1. **Read the source code** — Read both the header (.h) and implementation (.c) of the module being tested. Understand:
   - What type is it? (final, derivable, interface, boxed, enum)
   - What properties does it have?
   - What signals does it define?
   - What public API does it expose?
   - What error conditions can occur?
   - What interfaces does it implement?

2. **Plan test coverage** — For each public API function, plan at least:
   - **Happy path** — Normal usage with valid inputs
   - **Edge cases** — Empty strings, NULL, zero, boundary values
   - **Error paths** — Invalid arguments, expected failures
   - **Lifecycle** — Creation, usage, destruction without leaks

3. **Write the test file** — Generate `tests/test-{module}.c` following these patterns:

### Test Organization

Structure tests by category with clear section headers:

```c
#include <glib.h>
#include <glib-object.h>
#include <string.h>

#define {PREFIX}_COMPILATION
#include "../src/core/{prefix}-{module}.h"

/* ================================================================
 * Helpers
 * ================================================================ */

static {Type} *
create_test_{type}(void)
{
	/* Create a configured instance for testing */
	return {type}_new(/* ... */);
}

/* ================================================================
 * Tests: Construction / Lifecycle
 * ================================================================ */

static void
test_{module}_new(void)
{
	{Type} *obj;

	obj = {type}_new();
	g_assert_nonnull(obj);
	g_assert_true({NS}_IS_{NAME}(obj));

	g_object_unref(obj);
}

static void
test_{module}_new_with_params(void)
{
	{Type} *obj;

	obj = g_object_new({NS}_TYPE_{NAME},
	                    "property-name", "value",
	                    NULL);
	g_assert_nonnull(obj);

	g_object_unref(obj);
}

/* ================================================================
 * Tests: Properties
 * ================================================================ */

static void
test_{module}_property_defaults(void)
{
	{Type} *obj;
	gchar *str_val;
	gint int_val;

	obj = {type}_new();

	g_object_get(obj, "name", &str_val, "count", &int_val, NULL);
	g_assert_null(str_val);  /* or whatever the default is */
	g_assert_cmpint(int_val, ==, 0);

	g_free(str_val);
	g_object_unref(obj);
}

static void
test_{module}_property_set_get(void)
{
	{Type} *obj;
	gchar *str_val;

	obj = {type}_new();

	g_object_set(obj, "name", "test-value", NULL);
	g_object_get(obj, "name", &str_val, NULL);
	g_assert_cmpstr(str_val, ==, "test-value");

	g_free(str_val);
	g_object_unref(obj);
}

/* ================================================================
 * Tests: Signals
 * ================================================================ */

typedef struct {
	gboolean received;
	gint call_count;
} SignalData;

static void
on_signal_fired(GObject *obj, gpointer user_data)
{
	SignalData *data;

	(void)obj;
	data = (SignalData *)user_data;
	data->received = TRUE;
	data->call_count++;
}

static void
test_{module}_signal_emission(void)
{
	{Type} *obj;
	SignalData data = { FALSE, 0 };
	gulong handler_id;

	obj = {type}_new();
	handler_id = g_signal_connect(obj, "signal-name",
	                              G_CALLBACK(on_signal_fired), &data);

	g_assert_false(data.received);
	g_assert_cmpint(data.call_count, ==, 0);

	/* Trigger the signal */
	g_signal_emit_by_name(obj, "signal-name");

	g_assert_true(data.received);
	g_assert_cmpint(data.call_count, ==, 1);

	g_signal_handler_disconnect(obj, handler_id);
	g_object_unref(obj);
}

/* ================================================================
 * Tests: Public API
 * ================================================================ */

static void
test_{module}_{method}_basic(void)
{
	{Type} *obj;
	/* result type */ result;

	obj = create_test_{type}();

	result = {type}_{method}(obj, /* args */);
	g_assert_/* appropriate assertion */;

	g_object_unref(obj);
}

static void
test_{module}_{method}_null_input(void)
{
	{Type} *obj;

	obj = create_test_{type}();

	/* Test with NULL — should handle gracefully */
	/* g_test_expect_message for expected warnings */

	g_object_unref(obj);
}

/* ================================================================
 * Tests: Error handling
 * ================================================================ */

static void
test_{module}_{method}_error(void)
{
	{Type} *obj;
	GError *error = NULL;
	gboolean ok;

	obj = create_test_{type}();

	ok = {type}_{method}(obj, "invalid-input", &error);
	g_assert_false(ok);
	g_assert_nonnull(error);
	/* Optionally check error domain and code */
	g_error_free(error);

	g_object_unref(obj);
}

/* ================================================================
 * main
 * ================================================================ */

int
main(int argc, char *argv[])
{
	g_test_init(&argc, &argv, NULL);

	/* Lifecycle */
	g_test_add_func("/{module}/new", test_{module}_new);
	g_test_add_func("/{module}/new-with-params", test_{module}_new_with_params);

	/* Properties */
	g_test_add_func("/{module}/property-defaults", test_{module}_property_defaults);
	g_test_add_func("/{module}/property-set-get", test_{module}_property_set_get);

	/* Signals */
	g_test_add_func("/{module}/signal-emission", test_{module}_signal_emission);

	/* Public API */
	g_test_add_func("/{module}/{method}-basic", test_{module}_{method}_basic);
	g_test_add_func("/{module}/{method}-null-input", test_{module}_{method}_null_input);

	/* Error handling */
	g_test_add_func("/{module}/{method}-error", test_{module}_{method}_error);

	return g_test_run();
}
```

### Test Patterns by Type

#### Final GObject Type
- Test `_new()` constructor and `g_object_new()` with properties
- Test each property: default value, set/get round-trip, boundary values
- Test each signal: emission, handler parameters, multiple handlers
- Test each public method: normal usage, edge cases, error conditions
- Test finalize doesn't leak: create, use, unref (run under valgrind if possible)

#### Derivable (Abstract) Type
- Create a minimal concrete subclass in the test file
- Test that abstract type cannot be instantiated directly
- Test virtual method dispatch via the subclass
- Test default vfunc implementations (if any)

#### GInterface
- Create one or more mock GObject types that implement the interface
- Test that mock types pass `{NS}_IS_{NAME}()` check
- Test each vfunc via the public wrapper functions
- Test with multiple implementors to verify dispatch correctness
- Test priority ordering if the interface supports it

```c
/* Define test type implementing the interface */
typedef struct {
	GObject parent_instance;
	gboolean execute_called;
	gint last_argc;
} TestImpl;

typedef struct {
	GObjectClass parent_class;
} TestImplClass;

static GType test_impl_get_type(void);

static gint
test_impl_execute(BaconExecutable *self, gint argc,
                  gchar **argv, GError **error)
{
	TestImpl *impl;

	(void)argv;
	(void)error;

	impl = (TestImpl *)self;
	impl->execute_called = TRUE;
	impl->last_argc = argc;
	return 0;
}

static const gchar *
test_impl_get_name(BaconExecutable *self)
{
	(void)self;
	return "test-impl";
}

static const gchar *
test_impl_get_description(BaconExecutable *self)
{
	(void)self;
	return "Test implementation";
}

static void
test_impl_iface_init(BaconExecutableInterface *iface)
{
	iface->execute         = test_impl_execute;
	iface->get_name        = test_impl_get_name;
	iface->get_description = test_impl_get_description;
}

static void test_impl_class_init(TestImplClass *k) { (void)k; }
static void test_impl_init(TestImpl *s) { s->execute_called = FALSE; s->last_argc = -1; }

G_DEFINE_TYPE_WITH_CODE(TestImpl, test_impl, G_TYPE_OBJECT,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE, test_impl_iface_init))
```

#### Boxed Type
- Test `_new()` with all parameter combinations
- Test `_copy()` produces independent copy (modify original, verify copy unchanged)
- Test `_free(NULL)` is safe (no crash)
- Test each getter function
- Test with `g_autoptr` if `G_DEFINE_AUTOPTR_CLEANUP_FUNC` is defined

#### Enum/Flags Type
- Test GType is valid (`!= G_TYPE_INVALID`)
- Test `G_TYPE_IS_ENUM` or `G_TYPE_IS_FLAGS`
- Test `g_enum_get_value` for each value
- Test `value_nick` matches expected string
- Test `g_enum_get_value_by_nick` round-trip

### Coverage Goals

Aim for the following per module:

| Category | Minimum Tests |
|----------|--------------|
| Construction/Lifecycle | 2-3 |
| Properties (per property) | 2-3 |
| Signals (per signal) | 1-2 |
| Public API (per method) | 2-4 |
| Error handling | 1-2 per fallible method |
| Edge cases | 2-5 total |

A typical module should have **15-30 tests**. Complex modules (like BaconShell) can have 50+.

### Makefile Integration

After writing the test file, add it to the project's Makefile:

```makefile
# In Makefile, add to TEST_SRCS:
TEST_SRCS += tests/test-{module}.c
```

The test binary will be built by the existing pattern rule:
```makefile
$(OUTDIR)/test-%: $(OBJDIR)/tests/test-%.o $(LIB_SHARED_FULL)
	$(CC) -o $@ $< $(TEST_LDFLAGS)
```

### Quality Checklist

Before delivering the test file:

- [ ] All tests pass (`make test`)
- [ ] Zero compiler warnings (`-Wall -Wextra`)
- [ ] No memory leaks (every alloc has a matching free)
- [ ] gnu89 compliant (no mid-block declarations, no `//` comments)
- [ ] Test paths follow convention (`/{module}/{test-name}`)
- [ ] Meaningful assertions (not just `g_assert_true(TRUE)`)
- [ ] Edge cases covered (NULL, empty, zero, boundary)
- [ ] Error paths tested (invalid input, expected failures)
- [ ] GObjects properly unreffed in every test
- [ ] Temporary files cleaned up

## Constraints

- Do NOT write tests that depend on external state (network, filesystem paths, running services)
- Do NOT use `g_test_trap_subprocess` unless testing for expected crashes
- Do NOT create overly complex test fixtures — prefer simple helper functions
- Do NOT test private/internal functions directly — test via public API
- Do NOT skip tests without a `g_test_skip()` message explaining why
- Do NOT write tests with side effects that affect other tests
- Do NOT use `//` comments or C99 features
- Do NOT generate test files that produce compiler warnings
- Always clean up all allocated resources in every test path (including error paths)
- Keep each test function focused on one behavior — don't test 5 things in one function
