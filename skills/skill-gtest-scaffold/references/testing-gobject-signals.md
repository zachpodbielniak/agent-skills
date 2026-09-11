#### Testing GObject Signals

```c
typedef struct {
	gboolean received;
	gchar *last_value;
} SignalData;

static void
on_activated(GObject *obj, gpointer user_data)
{
	SignalData *data;

	(void)obj;
	data = (SignalData *)user_data;
	data->received = TRUE;
}

static void
test_shell_activated_signal(void)
{
	BaconShell *shell;
	SignalData data = { FALSE, NULL };
	gulong handler_id;

	shell = bacon_shell_new();
	handler_id = g_signal_connect(shell, "activated",
	                              G_CALLBACK(on_activated), &data);

	g_assert_false(data.received);

	g_signal_emit_by_name(shell, "activated");
	g_assert_true(data.received);

	g_signal_handler_disconnect(shell, handler_id);
	g_object_unref(shell);
}
```
