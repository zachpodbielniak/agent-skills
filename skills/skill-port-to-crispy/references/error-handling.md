#### Error Handling

Python `try/except` becomes C return-value checking with `GError`:

```c
/* Python: raise ValueError("bad input") */
g_set_error (error, G_IO_ERROR, G_IO_ERROR_INVALID_DATA, "bad input");
return NULL;

/* Python: try: ... except: ... */
g_autoptr(GError) err = NULL;
if (!g_file_get_contents (path, &data, NULL, &err))
{
	g_printerr ("Error: %s\n", err->message);
	return EXIT_GENERAL_ERROR;
}

/* Python: print(msg, file=sys.stderr) */
g_printerr ("Error: %s\n", msg);

/* Python: print(msg) */
g_print ("%s\n", msg);
```
