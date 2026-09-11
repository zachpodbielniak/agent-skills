#### Async / Event Loop

```c
/* Python: asyncio event loop -> GMainLoop */
GMainLoop *loop = g_main_loop_new (NULL, FALSE);
g_timeout_add (100, tick_callback, user_data);           /* periodic */
g_timeout_add_seconds (30, refresh_callback, user_data); /* periodic (sec) */

/* GIOChannel for stdin input (TUI key handling) */
GIOChannel *stdin_ch = g_io_channel_unix_new (STDIN_FILENO);
g_io_add_watch (stdin_ch, G_IO_IN, stdin_callback, user_data);

g_main_loop_run (loop);
```
