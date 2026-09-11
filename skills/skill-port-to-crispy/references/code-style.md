### Code Style

- Standard: `gnu89` exclusively, compiled with `gcc`
- Indentation: TAB characters (4-space width)
- Comments: `/* comment */` only — never `//`
- Naming: defines `UPPERCASE_SNAKE_CASE`, structs `PrefixPascalCase`, variables/functions `lowercase_snake_case`, static helpers `_underscore_prefix`
- Defines use parentheses: `#define EXIT_CODE (1)`
- All functions must have GObject Introspection compatible doc comments
- Function signatures — return type on its own line, aligned parameters:

```c
static gchar *
my_item_get_title (MyItem   *item,
                   gboolean  with_id)
{
	/* implementation */
}
```
