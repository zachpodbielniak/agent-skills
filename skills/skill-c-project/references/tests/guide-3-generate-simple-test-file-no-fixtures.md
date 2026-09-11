### 3. Generate Simple Test File (No Fixtures)

For testing pure functions, enums, boxed types, and stateless operations:

```c
#include <glib.h>
#include <glib-object.h>
#include <string.h>

/* Project includes - adjust based on project structure */
#ifndef BACON_COMPILATION
#define BACON_COMPILATION
#endif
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
