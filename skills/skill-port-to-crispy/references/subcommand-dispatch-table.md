#### Subcommand Dispatch Table

```c
/* Function pointer type for command handlers */
typedef gint (*CmdFunc) (gint argc, gchar **argv, GlobalOpts *g, Config *c);

/* Dispatch table entry */
typedef struct {
	const gchar *name;
	const gchar *help;
	CmdFunc      handler;
} Subcommand;

/* Sentinel-terminated dispatch table */
static const Subcommand SUBCOMMANDS[] = {
	{ "init",   "Initialize project",  cmd_init },
	{ "list",   "List items",          cmd_list },
	{ "show",   "Show item details",   cmd_show },
	{ NULL, NULL, NULL }
};

/* Lookup in main() */
for (i = 0; SUBCOMMANDS[i].name != NULL; i++)
{
	if (g_strcmp0 (SUBCOMMANDS[i].name, cmd_name) == 0)
		return SUBCOMMANDS[i].handler (cmd_argc, cmd_argv, global, config);
}
```
