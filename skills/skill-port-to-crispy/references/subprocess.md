#### Subprocess

```c
/* Python: subprocess.run(["cmd", "arg"], capture_output=True, text=True) */
gchar *argv[] = { "cmd", "arg", NULL };
gchar *out = NULL, *err = NULL;
gint rc = 0;
g_spawn_sync (NULL, argv, NULL, G_SPAWN_SEARCH_PATH,
              NULL, NULL, &out, &err, &rc, &error);
```
