#### Rules

1. Every `g_new0()` / `g_strdup()` / `g_strdup_printf()` must have a free path
2. Use `g_autoptr(Type)` for automatic scope cleanup wherever possible
3. Use `g_autofree gchar *` for strings freed at scope exit
4. Use `g_steal_pointer(&var)` to transfer ownership out of an autoptr
5. Every struct needs a `_free()` function that checks `if (!ptr) return;` first
6. Every struct needs `G_DEFINE_AUTOPTR_CLEANUP_FUNC(Type, type_free)`
7. Use `g_clear_pointer()` for ref-counted types in free functions
