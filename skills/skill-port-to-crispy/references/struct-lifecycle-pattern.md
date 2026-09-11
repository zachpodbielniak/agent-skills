#### Struct Lifecycle Pattern

```c
/* 1. Forward declare */
typedef struct _MyItem MyItem;

/* 2. Define */
struct _MyItem {
	gchar       *name;
	gint         count;
	GDateTime   *created;
	GPtrArray   *children;    /* element-type: MyItem* */
};

/* 3. Free function -- NULL-safe, frees every member */
static void
my_item_free (MyItem *item)
{
	if (!item) return;
	g_free (item->name);
	g_clear_pointer (&item->created, g_date_time_unref);
	g_clear_pointer (&item->children, g_ptr_array_unref);
	g_free (item);
}

/* 4. Enable g_autoptr */
G_DEFINE_AUTOPTR_CLEANUP_FUNC (MyItem, my_item_free)

/* 5. Usage */
g_autoptr(MyItem) item = g_new0 (MyItem, 1);
item->name = g_strdup ("example");
item->count = 5;
item->created = g_date_time_new_now_utc ();
item->children = g_ptr_array_new_with_free_func ((GDestroyNotify) my_item_free);
```
