#### Testing GError Handling

```c
static void
test_database_double_open_fails(void)
{
	LcDatabase *db;
	GError *error = NULL;
	gboolean ok;

	db = create_test_db();  /* helper, opens :memory: */

	ok = lc_database_open(db, ":memory:", &error);
	g_assert_false(ok);
	g_assert_nonnull(error);
	g_error_free(error);

	g_object_unref(db);
}
```
