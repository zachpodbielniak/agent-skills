#### Registry / Lookup Pattern

Python dicts of static config become sentinel-terminated struct arrays:

```c
/* Python:
 * PREFIXES = {"task": "PROJ", "bug": "BUG", "research": "RESEARCH"}
 */
typedef struct {
	const gchar *type;
	const gchar *prefix;
} TypePrefixEntry;

static const TypePrefixEntry PREFIXES[] = {
	{ "task",      "PROJ" },
	{ "bug",       "BUG" },
	{ "research",  "RESEARCH" },
	{ NULL, NULL }   /* sentinel */
};

static const gchar *
get_prefix_for_type (const gchar *type)
{
	gint i;
	for (i = 0; PREFIXES[i].type != NULL; i++)
	{
		if (g_strcmp0 (PREFIXES[i].type, type) == 0)
			return PREFIXES[i].prefix;
	}
	return NULL;
}
```
