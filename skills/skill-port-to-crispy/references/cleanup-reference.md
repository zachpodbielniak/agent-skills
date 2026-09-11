#### Cleanup Reference

| Type | Free Function |
|------|---------------|
| `gchar *` | `g_free()` or `g_autofree` |
| `gchar **` (GStrv) | `g_strfreev()` |
| `GPtrArray *` | `g_ptr_array_unref()` |
| `GHashTable *` | `g_hash_table_destroy()` |
| `GDateTime *` | `g_date_time_unref()` |
| `GDate *` | `g_date_free()` |
| `GString *` | `g_string_free (s, TRUE)` (or `FALSE` to keep chars) |
| `GRegex *` | `g_regex_unref()` |
| `GMatchInfo *` | `g_match_info_free()` |
| `GError *` | `g_error_free()` or `g_autoptr` |
| `GOptionContext *` | `g_option_context_free()` or `g_autoptr` |
| `JsonBuilder *` | `g_object_unref()` |
| `JsonParser *` | `g_object_unref()` |
| `JsonGenerator *` | `g_object_unref()` |
