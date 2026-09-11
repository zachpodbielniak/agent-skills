#### HTTP Server (libsoup)

```c
/* Python: @app.route('/api/items', methods=['GET']) */
soup_server_add_handler (server, "/api/items", handle_get_items, app, NULL);

/* Handler signature */
static void
handle_get_items (SoupServer        *server,
                  SoupServerMessage *msg,
                  const gchar       *path,
                  GHashTable        *query,
                  gpointer           user_data)
{
	MyApp *app = (MyApp *) user_data;

	/* Build JSON response */
	g_autofree gchar *json = build_json_response (app);
	SoupMessageHeaders *hdrs = soup_server_message_get_response_headers (msg);
	soup_message_headers_replace (hdrs, "Content-Type", "application/json");
	SoupMessageBody *body = soup_server_message_get_response_body (msg);
	soup_message_body_append (body, SOUP_MEMORY_COPY, json, strlen (json));
	soup_server_message_set_status (msg, 200, NULL);
}
```
