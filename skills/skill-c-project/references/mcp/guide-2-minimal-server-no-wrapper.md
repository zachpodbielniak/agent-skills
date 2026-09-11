### 2. Minimal Server (No Wrapper)

For simple servers with a few tools, no wrapper GObject is needed:

```c
#!/usr/bin/env crispy
#define CRISPY_PARAMS "-std=gnu89 -O2 $(pkg-config --cflags --libs glib-2.0 gobject-2.0 gio-2.0 json-glib-1.0 mcp-glib-1.0)"

/*
 * my-mcp-server — MCP server for {description}
 * Copyright (C) 2026  {Author} — AGPLv3
 */

#include <mcp.h>
#include <glib.h>
#include <json-glib/json-glib.h>
#include <stdio.h>

static GMainLoop *main_loop = NULL;

/* ================================================================
 * Tool: hello_world
 * ================================================================ */

static McpToolResult *
handle_hello(McpServer   *server,
             const gchar *tool_name,
             JsonObject  *arguments,
             gpointer     user_data)
{
	McpToolResult *result;
	const gchar *name;

	(void)server;
	(void)tool_name;
	(void)user_data;

	name = json_object_get_string_member_with_default(arguments, "name", "World");

	result = mcp_tool_result_new(FALSE);
	mcp_tool_result_add_text(result, g_strdup_printf("Hello, %s!", name));

	return result;
}

static McpTool *
create_hello_tool(void)
{
	McpTool *tool;
	JsonBuilder *builder;
	JsonNode *schema;

	/* Build JSON Schema for input parameters */
	builder = json_builder_new();
	json_builder_begin_object(builder);
	json_builder_set_member_name(builder, "type");
	json_builder_add_string_value(builder, "object");
	json_builder_set_member_name(builder, "properties");
	json_builder_begin_object(builder);
	json_builder_set_member_name(builder, "name");
	json_builder_begin_object(builder);
	json_builder_set_member_name(builder, "type");
	json_builder_add_string_value(builder, "string");
	json_builder_set_member_name(builder, "description");
	json_builder_add_string_value(builder, "Name to greet");
	json_builder_end_object(builder);
	json_builder_end_object(builder);
	json_builder_end_object(builder);

	schema = json_builder_get_root(builder);
	tool = mcp_tool_new("hello_world", "Say hello to someone", schema);

	json_node_unref(schema);
	g_object_unref(builder);

	return tool;
}

/* ================================================================
 * Server lifecycle
 * ================================================================ */

static void
on_client_disconnected(McpServer *server,
                       gpointer   user_data)
{
	(void)server;
	(void)user_data;

	g_main_loop_quit(main_loop);
}

int
main(int argc, char **argv)
{
	McpServer *server;
	McpTool *tool;

	(void)argc;
	(void)argv;

	main_loop = g_main_loop_new(NULL, FALSE);

	/* Create server */
	server = mcp_server_new("my-mcp-server", "0.1.0");

	/* Register tools */
	tool = create_hello_tool();
	mcp_server_add_tool(server, tool, handle_hello, NULL, NULL);
	g_object_unref(tool);

	/* Connect signals */
	g_signal_connect(server, "client-disconnected",
	                 G_CALLBACK(on_client_disconnected), NULL);

	/* Start on stdio */
	mcp_server_start_async(server,
	                       mcp_stdio_transport_new(),
	                       NULL, NULL, NULL);

	g_main_loop_run(main_loop);

	/* Cleanup */
	g_object_unref(server);
	g_main_loop_unref(main_loop);

	return 0;
}
```
