#### Main: `main.c`

```c
#include "my-mcp-server.h"
#include <glib.h>
#include <signal.h>

static GMainLoop *main_loop = NULL;

static void
on_client_disconnected(McpServer *server,
                       gpointer   user_data)
{
	(void)server;
	(void)user_data;

	g_main_loop_quit(main_loop);
}

static void
handle_sigint(int signum)
{
	(void)signum;
	if (main_loop != NULL)
		g_main_loop_quit(main_loop);
}

int
main(int argc, char **argv)
{
	MyMcpServer *server;
	McpServer *mcp;

	(void)argc;
	(void)argv;

	signal(SIGINT, handle_sigint);
	signal(SIGTERM, handle_sigint);

	main_loop = g_main_loop_new(NULL, FALSE);

	server = my_mcp_server_new();
	mcp = my_mcp_server_get_mcp_server(server);

	g_signal_connect(mcp, "client-disconnected",
	                 G_CALLBACK(on_client_disconnected), NULL);

	my_mcp_server_start(server);

	g_main_loop_run(main_loop);

	g_object_unref(server);
	g_main_loop_unref(main_loop);

	return 0;
}
```
