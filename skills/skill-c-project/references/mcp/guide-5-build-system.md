### 5. Build System

#### Makefile for MCP server:

```makefile
include config.mk

SRCS := src/main.c src/my-mcp-server.c
OBJS := $(patsubst src/%.c,$(OBJDIR)/%.o,$(SRCS))

CFLAGS += $(shell pkg-config --cflags mcp-glib-1.0 json-glib-1.0)
LDFLAGS += $(shell pkg-config --libs mcp-glib-1.0 json-glib-1.0)

all: $(OUTDIR)/my-mcp-server

$(OUTDIR)/my-mcp-server: $(OBJS)
	@mkdir -p $(dir $@)
	$(CC) -o $@ $^ $(LDFLAGS)

$(OBJDIR)/%.o: src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

clean:
	rm -rf $(BUILDDIR)

.PHONY: all clean
```

#### As bundled dependency (from another project):

```makefile
# In config.mk:
MCP_GLIB_DIR    := deps/mcp-glib
MCP_GLIB_STATIC := $(MCP_GLIB_DIR)/build/libmcp-glib-1.0.a
MCP_GLIB_CFLAGS := -I$(MCP_GLIB_DIR)/src
MCP_GLIB_LIBS   := $(MCP_GLIB_STATIC)

# In Makefile:
$(MCP_GLIB_STATIC):
	$(MAKE) -C $(MCP_GLIB_DIR) lib
```
