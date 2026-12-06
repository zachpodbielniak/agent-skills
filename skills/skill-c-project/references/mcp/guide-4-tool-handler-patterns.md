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

#### Deferred Tool with a Worker Thread (required for any I/O)

Tool handlers registered with `mcp_server_add_tool()` run on the server's main loop and return their result at once. Use them only for bounded, in-memory work. A tool that reads or writes files, runs a process, queries a database, calls a network service, or does size-dependent compute is registered with `mcp_server_add_deferred_tool()`. The handler validates and copies its arguments, retains the `McpToolCall`, starts a worker, and returns. The completion answers the call on the loop. See [main-loop offload](../main-loop-offload.md).

```c
/*
 * DuJob:
 *
 * Inputs copied for the worker, plus the call to answer. The worker
 * reads only @path; @call is used on the loop thread only.
 */
typedef struct {
	gchar       *path;
	McpToolCall *call;
} DuJob;

static void
du_job_free(
	gpointer data
){
	DuJob *job;

	job = (DuJob *)data;
	g_free(job->path);
	g_clear_object(&job->call);
	g_free(job);
}

/* Runs on a GIO worker thread: the blocking subprocess wait belongs here. */
static void
du_worker(
	GTask        *task,
	gpointer      source_object,
	gpointer      task_data,
	GCancellable *cancellable
){
	DuJob *job;
	const gchar *argv[4];
	gchar *out;
	gint status;
	GError *error;

	(void)source_object;
	(void)cancellable;
	job = (DuJob *)task_data;
	out = NULL;
	error = NULL;

	/* argv vector, no shell: the path cannot inject commands. */
	argv[0] = "du";
	argv[1] = "-sh";
	argv[2] = job->path;
	argv[3] = NULL;
	if (!g_spawn_sync(NULL, (gchar **)argv, NULL, G_SPAWN_SEARCH_PATH,
			NULL, NULL, &out, NULL, &status, &error)
	    || !g_spawn_check_wait_status(status, &error)) {
		g_free(out);
		g_task_return_error(task, error);
		return;
	}
	g_task_return_pointer(task, out, g_free);
}

/* Runs on the loop thread: turn the worker's result into the tool answer. */
static void
du_done(
	GObject      *source_object,
	GAsyncResult *result,
	gpointer      user_data
){
	DuJob *job;
	g_autoptr(McpToolResult) answer = NULL;
	g_autoptr(GError) error = NULL;
	g_autofree gchar *out = NULL;

	(void)source_object;
	(void)user_data;
	job = (DuJob *)g_task_get_task_data(G_TASK(result));
	out = (gchar *)g_task_propagate_pointer(G_TASK(result), &error);

	answer = mcp_tool_result_new(out == NULL);
	mcp_tool_result_add_text(answer, out != NULL ? out : error->message);
	/* Returning after a client cancel is ignored by mcp-glib. */
	mcp_tool_call_return_result(job->call, answer);
}

/* Deferred handler: validate and copy on the loop, then hand off and return. */
static void
handle_disk_usage(
	McpServer   *server,
	McpToolCall *call,
	gpointer     user_data
){
	g_autoptr(GTask) task = NULL;
	g_autoptr(McpToolResult) answer = NULL;
	JsonObject *args;
	const gchar *path;
	DuJob *job;

	(void)server;
	(void)user_data;
	args = mcp_tool_call_get_arguments(call);
	path = args != NULL
		? json_object_get_string_member_with_default(args, "path", NULL)
		: NULL;
	if (path == NULL) {
		answer = mcp_tool_result_new(TRUE);
		mcp_tool_result_add_text(answer, "Missing required parameter: path");
		mcp_tool_call_return_result(call, answer);
		return;
	}

	job = (DuJob *)g_new0(DuJob, 1);
	job->path = g_strdup(path);
	job->call = (McpToolCall *)g_object_ref(call);

	/* The call's cancellable fires on notifications/cancelled or disconnect. */
	task = g_task_new(NULL, mcp_tool_call_get_cancellable(call), du_done, NULL);
	g_task_set_task_data(task, job, du_job_free);
	g_task_run_in_thread(task, du_worker);
}

/* Registration: mcp_server_add_deferred_tool(server, tool, handle_disk_usage, NULL, NULL); */
```
