#### Temporary File Helper

```c
static gchar *
write_temp_file(const gchar *suffix,
                const gchar *content)
{
	gchar *tmpl;
	gchar *path;
	GError *error = NULL;
	gint fd;

	tmpl = g_strdup_printf("test-XXXXXX%s", suffix);
	fd = g_file_open_tmp(tmpl, &path, &error);
	g_free(tmpl);
	g_assert_no_error(error);
	g_assert_cmpint(fd, >=, 0);

	g_assert_true(g_file_set_contents(path, content, -1, &error));
	g_assert_no_error(error);
	close(fd);

	return path;
}
```
