#### Collections

```c
/* GPtrArray (Python list) */
GPtrArray *arr = g_ptr_array_new_with_free_func ((GDestroyNotify) item_free);
g_ptr_array_add (arr, item);                        /* list.append() */
MyType *t = g_ptr_array_index (arr, i);              /* list[i] */
for (i = 0; i < arr->len; i++) { ... }              /* for x in list */
g_ptr_array_sort (arr, (GCompareFunc) cmp_func);     /* sorted() */
g_ptr_array_unref (arr);                             /* cleanup */

/* GHashTable (Python dict) */
GHashTable *ht = g_hash_table_new_full (g_str_hash, g_str_equal, g_free, g_free);
g_hash_table_insert (ht, g_strdup (key), g_strdup (val));  /* dict[k] = v */
gchar *v = g_hash_table_lookup (ht, key);                  /* dict.get(k) */
gboolean has = g_hash_table_contains (ht, key);             /* k in dict */
g_hash_table_destroy (ht);                                  /* cleanup */

/* Sentinel-terminated arrays (Python tuple/frozen list of constants) */
static const gchar *ITEMS[] = { "a", "b", "c", NULL };
for (i = 0; ITEMS[i] != NULL; i++) { ... }
```
