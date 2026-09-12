### 1. Gather Requirements

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Project name** | Yes | — | e.g., `bacon`, `demo`, `my-project` |
| **Library name** | No | `lib{project}-1.0` | Shared library name |
| **API version** | No | `1.0` | Library API version |
| **Build type** | No | both | `library`, `executable`, or `both` |
| **pkg-config deps** | Yes | `glib-2.0 gobject-2.0` | Space-separated package names |
| **Optional deps** | No | none | Conditional features (e.g., Wayland, MCP) |
| **Bundled deps** | No | none | Deps built from source in `deps/` |
| **Module support** | No | no | Whether to build `.so` plugin modules |
| **GIR support** | No | no | GObject Introspection generation |
| **Test support** | No | yes | Build and run GTest binaries |
