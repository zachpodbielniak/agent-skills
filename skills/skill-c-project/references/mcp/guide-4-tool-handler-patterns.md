### 4. Tool Handler Patterns

#### Returning Text Results

```c
static McpToolResult *
handle_query(McpServer *server, const gchar *name,
             JsonObject *args, gpointer user_data)
{
	McpToolResult *result;

	(void)server;
	(void)name;
	(void)user_data;

	result = mcp_tool_result_new(FALSE);  /* FALSE = not an error */
	mcp_tool_result_add_text(result, g_strdup("Query result here"));

	return result;
}
```

#### Returning Errors

```c
static McpToolResult *
handle_risky(McpServer *server, const gchar *name,
             JsonObject *args, gpointer user_data)
{
	McpToolResult *result;
	const gchar *path;

	(void)server;
	(void)name;
	(void)user_data;

	path = json_object_get_string_member_with_default(args, "path", NULL);
	if (path == NULL) {
		result = mcp_tool_result_new(TRUE);  /* TRUE = error */
		mcp_tool_result_add_text(result, g_strdup("Missing required parameter: path"));
		return result;
	}

	/* ... do work ... */

	result = mcp_tool_result_new(FALSE);
	mcp_tool_result_add_text(result, g_strdup("Success"));
	return result;
}
```

#### Extracting Parameters

```c
/* String parameter */
const gchar *name = json_object_get_string_member_with_default(args, "name", "default");

/* Integer parameter */
gint64 count = json_object_get_int_member_with_default(args, "count", 10);

/* Boolean parameter */
gboolean verbose = json_object_get_boolean_member_with_default(args, "verbose", FALSE);

/* Required parameter (check existence) */
if (!json_object_has_member(args, "session_id")) {
	result = mcp_tool_result_new(TRUE);
	mcp_tool_result_add_text(result, g_strdup("Missing required: session_id"));
	return result;
}
const gchar *session_id = json_object_get_string_member(args, "session_id");
```
