### 7. Async Interface Pattern

For interfaces with async operations, use the GLib async pattern:

```c
struct _LcChannelInterface
{
	GTypeInterface parent_iface;

	void      (*connect_async)  (LcChannel           *self,
	                             GCancellable        *cancellable,
	                             GAsyncReadyCallback  cb,
	                             gpointer             data);
	gboolean  (*connect_finish) (LcChannel    *self,
	                             GAsyncResult *res,
	                             GError      **err);
};
```

Each async operation has an `_async` / `_finish` pair. The `_finish` function takes a `GAsyncResult` and returns the result or sets `GError`.
