#### Conditional Test Skipping

```c
static void
test_compiler_new(void)
{
	DemoConfigCompiler *compiler;
	GError *error = NULL;

	if (g_find_program_in_path("gcc") == NULL) {
		g_test_skip("gcc not found in PATH");
		return;
	}

	compiler = demo_config_compiler_new(&error);
	g_assert_no_error(error);
	g_assert_nonnull(compiler);

	g_object_unref(compiler);
}
```
