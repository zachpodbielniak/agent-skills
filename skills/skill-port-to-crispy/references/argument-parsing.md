#### Argument Parsing

Python `argparse` → GLib `GOptionContext` with two-pass parsing for subcommands:

```c
/* 1. Define entries (sentinel-terminated) */
GOptionEntry entries[] = {
	{ "verbose", 'v', 0, G_OPTION_ARG_NONE, &verbose, "Verbose output", NULL },
	{ "output",  'o', 0, G_OPTION_ARG_STRING, &output, "Output file", "FILE" },
	{ NULL }
};

/* 2. Find command index (first non-flag arg) */
cmd_idx = find_command_index (argc, argv);

/* 3. Copy only global args for parsing */
gint global_argc = cmd_idx > 0 ? cmd_idx : argc;
gchar **global_argv = g_new0 (gchar *, global_argc + 1);
for (i = 0; i < global_argc; i++)
	global_argv[i] = g_strdup (argv[i]);

/* 4. Parse global args */
context = g_option_context_new ("<command> [options]");
g_option_context_add_main_entries (context, entries, NULL);
g_option_context_set_ignore_unknown_options (context, TRUE);
g_option_context_parse (context, &global_argc, &global_argv, &error);
g_strfreev (global_argv);

/* 5. Dispatch: cmd_argv = argv + cmd_idx */
```
