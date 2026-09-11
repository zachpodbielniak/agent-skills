### What is Crispy

Crispy is a C script runner. It reads a `CRISPY_PARAMS` define from the source, compiles with `gcc`, caches the binary by content hash, and executes it. Scripts use `#!/usr/bin/env crispy` as their shebang. A thin bash wrapper (no extension) delegates to the `.c` file:

```bash
#!/bin/bash
exec "$(dirname "$(realpath "$0")")/my_tool.c" "$@"
```

Scripts are **single-file, self-contained** — no separate headers or compilation units. All code lives in one `.c` file.

Every crispy script starts with exactly this pattern:

```c
#!/usr/bin/env crispy
#define CRISPY_PARAMS "$(pkg-config --cflags --libs glib-2.0 json-glib-1.0) -Wno-unused-function"
```

`CRISPY_PARAMS` supports shell expansion. Common libraries and their pkg-config names:

| Library | pkg-config | Purpose |
|---------|-----------|---------|
| glib-2.0 | `glib-2.0` | Core (always included by crispy) |
| json-glib | `json-glib-1.0` | JSON parsing/building |
| yaml-glib | `yaml-glib-1.0` | YAML frontmatter |
| libsoup 3 | `libsoup-3.0` | HTTP server/client |
| mcp-glib | `mcp-glib-1.0` | MCP server |
| ncurses | `ncursesw` | TUI rendering |
