### Type Mapping

| Python | C (GLib) | Allocation | Free |
|--------|----------|------------|------|
| `str` | `gchar *` | `g_strdup()` | `g_free()` |
| `int` | `gint` | stack | — |
| `bool` | `gboolean` | stack (`TRUE`/`FALSE`) | — |
| `float` | `gdouble` | stack | — |
| `None` | `NULL` | — | — |
| `Optional[T]` | `T *` | check for `NULL` | same as `T` |
| `list[T]` | `GPtrArray *` | `g_ptr_array_new_with_free_func()` | `g_ptr_array_unref()` |
| `list[str]` | `GStrv` (`gchar **`) | `g_strdupv()` | `g_strfreev()` |
| `dict[K,V]` | `GHashTable *` | `g_hash_table_new_full()` | `g_hash_table_destroy()` |
| `datetime` | `GDateTime *` | `g_date_time_new_*()` | `g_date_time_unref()` |
| `date` | `GDate *` | `g_date_new()` | `g_date_free()` |
| `Enum` | `typedef enum { ... } Name;` | stack | — |
| `@dataclass` | struct + `_free()` + `G_DEFINE_AUTOPTR_CLEANUP_FUNC` | `g_new0()` | custom `_free()` |
