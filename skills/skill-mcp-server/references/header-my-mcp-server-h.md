#### Header: `my-mcp-server.h`

```c
#ifndef MY_MCP_SERVER_H
#define MY_MCP_SERVER_H

#include <mcp.h>
#include <glib-object.h>

G_BEGIN_DECLS

#define MY_TYPE_MCP_SERVER (my_mcp_server_get_type())

G_DECLARE_FINAL_TYPE(MyMcpServer, my_mcp_server, MY, MCP_SERVER, GObject)

MyMcpServer *
my_mcp_server_new(void);

McpServer *
my_mcp_server_get_mcp_server(MyMcpServer *self);

void
my_mcp_server_start(MyMcpServer *self);

G_END_DECLS

#endif /* MY_MCP_SERVER_H */
```
