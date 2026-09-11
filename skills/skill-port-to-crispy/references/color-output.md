#### Color Output

```c
static gboolean g_no_color = FALSE;

static gchar *
_c (const gchar *code, const gchar *text)
{
	if (g_no_color)
		return g_strdup (text);
	return g_strdup_printf ("\033[%sm%s\033[0m", code, text);
}

#define _red(t)    _c ("31", t)
#define _green(t)  _c ("32", t)
#define _yellow(t) _c ("33", t)
#define _cyan(t)   _c ("36", t)
#define _bold(t)   _c ("1", t)

/* Usage -- note: returns allocated string, use g_autofree */
g_autofree gchar *label = _red ("Error");
g_printerr ("%s: %s\n", label, msg);
```
