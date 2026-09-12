### Step 1: Gather Requirements

Collect the following parameters. Items marked with a default can be inferred if not provided.

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Project name** | Yes | — | kebab-case (e.g., `my-tool`, `bacon`, `demo`) |
| **Prefix** | Yes | — | Short UPPER prefix for macros/types (e.g., `BACON`, `DEMO`, `LC`, `POD`) |
| **Description** | Yes | — | One-line project description |
| **Build mode** | No | `both` | `library`, `executable`, or `both` |
| **API version** | No | `1.0` | Library API version (used in soname and pkg-config) |
| **pkg-config deps** | No | `glib-2.0 gobject-2.0 gio-2.0` | Space-separated package names |
| **Module system** | No | `no` | Enable plugin/module support (`yes`/`no`) |
| **Config system** | No | `no` for lib, `yes` for exe/both | YAML + C config via crispy/yaml-glib |
| **Data folder** | No | `no` for lib, `yes` for exe/both | data/ with logo, examples, default configs |
| **Examples dir** | No | `yes` for lib, `no` otherwise | examples/ with compilable sample programs |
| **GIR support** | No | `no` | GObject Introspection generation |
| **Container support** | No | `no` | Containerfile for podman deployment |
| **Git remote** | No | none | Remote URL for git origin |

**Decision Matrix — what gets generated per mode:**

| File/Directory | library | executable | both |
|---------------|---------|-----------|------|
| `src/main.c` | — | Yes | Yes |
| Static + shared library | Yes | — | Yes |
| pkg-config `.pc.in` | Yes | — | Yes |
| Header installation | Yes | — | Yes |
| `examples/` | Optional | — | Optional |
| `data/` | — | Optional | Optional |
| Config system (crispy/yaml-glib) | — | Optional | Optional |
| Module system | Optional | Optional | Optional |
| Container support | — | Optional | Optional |

---
