### Common Gotchas

1. **Missing sentinel**: Every `const gchar *[]`, `GOptionEntry[]`, and registry array MUST end with `{ NULL }`. Forgetting this causes segfaults.
2. **String comparison with `==`**: Always use `g_strcmp0()` — it handles NULL safely. Never compare strings with `==`.
3. **Ownership on insert**: `g_hash_table_insert()` takes ownership per the destroy functions passed to `_new_full()`. Always `g_strdup()` keys/values if the hash table frees them.
4. **`g_autoptr` scope**: The variable is freed at the end of the enclosing `{ }` block. Use `g_steal_pointer()` to keep it alive past that scope.
5. **`GOptionContext` mutates argv**: After `g_option_context_parse()`, `argc`/`argv` are modified (parsed args removed). Copy them first if you need the originals.
6. **`g_strdup_printf` allocates**: The return value is heap-allocated. Always assign to `g_autofree gchar *` or explicitly `g_free()`.
7. **`GString` free modes**: `g_string_free (buf, FALSE)` returns the `char *` data (caller owns). `g_string_free (buf, TRUE)` frees everything.
8. **Sort comparators**: `g_ptr_array_sort()` passes pointers-to-pointers. Dereference twice: `const Foo *a = *(const Foo **) pa;`
9. **Static literals vs allocated strings**: Registry entries use `const gchar *` (string literals, never freed). Dynamic data uses `gchar *` (must be freed). Don't `g_free()` a string literal.
10. **`g_clear_pointer` in free functions**: Use for ref-counted members (GDateTime, GPtrArray, GHashTable). It NULLs the pointer after freeing, preventing double-free.
11. **Forgetting `g_strfreev`**: After `g_strsplit()`, always free the result array with `g_strfreev()` — not `g_free()`.
12. **GLib integer types**: Use `gint`, `guint`, `gint64`, `gboolean` — not `int`, `unsigned`, `long`, `bool`. Stay in the GLib type system.
