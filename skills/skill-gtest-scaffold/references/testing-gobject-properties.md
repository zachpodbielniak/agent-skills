#### Testing GObject Properties

```c
static void
test_shell_properties(void)
{
	BaconShell *shell;
	gchar *name;
	gint count;

	shell = bacon_shell_new();
	g_assert_nonnull(shell);

	/* Test default values */
	g_object_get(shell, "name", &name, "count", &count, NULL);
	g_assert_null(name);
	g_assert_cmpint(count, ==, 0);

	/* Test setters */
	g_object_set(shell, "name", "test-shell", "count", 42, NULL);

	g_object_get(shell, "name", &name, "count", &count, NULL);
	g_assert_cmpstr(name, ==, "test-shell");
	g_assert_cmpint(count, ==, 42);

	g_free(name);
	g_object_unref(shell);
}
```
