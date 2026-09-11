### 1. Gather Requirements

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Server name** | Yes | — | Human-readable name (e.g., `gdb-mcp-server`) |
| **Server version** | No | `0.1.0` | Semantic version |
| **Tools** | Yes | — | List of tools with names, descriptions, and parameters |
| **Resources** | No | none | Static resources to expose |
| **Prompts** | No | none | Prompt templates to expose |
| **Wrapper GObject** | No | yes | Whether to wrap McpServer in a custom GObject class |
