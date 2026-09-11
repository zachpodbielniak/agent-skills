---
name: skill-new-c-project
description: >
  Scaffold GLib/GObject C projects with GNU Make, GTest, GIR, and optional modules, YAML/C configuration, and containers. Use to create, initialize, or bootstrap a new C library or application.
---

# Skill: GLib/GObject C Project Scaffolder

Generates a complete, buildable GLib/GObject C project skeleton following conventions
proven across multiple production projects (yaml-glib, bacon, gst, libreclaw, podomation).
Supports three build modes — library-only, executable-only, or both — with optional
module/plugin system, YAML+C configuration, container deployment, and GObject Introspection.
The output is a ready-to-build project with a single initial GObject type, test scaffold,
documentation structure, and all build infrastructure in place.

## GObject Design Principles

The scaffolded project should be designed for extensibility from the start. Follow these
GObject type system patterns when expanding beyond the initial scaffold:

- **Prefer derivable types (`G_DECLARE_DERIVABLE_TYPE`) over final types** for any class
  that may need specialization later. Use `G_DECLARE_FINAL_TYPE` only for leaf types that
  will never be subclassed (e.g., a concrete module implementation). The initial `{Prefix}App`
  type is generated as derivable so it can be extended.
- **Use GInterfaces liberally** for cross-cutting capabilities. If multiple unrelated types
  need the same behavior (e.g., serialization, event handling, configuration), define a
  GInterface rather than forcing a common base class. Modules implement interfaces to
  declare their capabilities — the module manager auto-detects them via `g_type_is_a()`.
- **Use GObject signals** for decoupled event notification. Any type that emits events
  (state changes, lifecycle events, data arrival) should define signals. This allows
  consumers to connect without the emitter knowing about them. The initial `{Prefix}App`
  type includes example signals (`started`, `stopped`) as a pattern to follow.
- **Use boxed types (`G_DEFINE_BOXED_TYPE`)** for lightweight value types that don't need
  the full GObject machinery (properties, signals, ref-counting via GObject). Boxed types
  are ideal for: messages, tokens, configuration entries, result structs, keys, and any
  data passed through signals or stored in collections. They support `g_autoptr()` cleanup
  and GObject Introspection.  Place boxed types in `src/boxed/`.
- **Use GObject properties** for configuration values on types. Properties enable
  introspection, data binding, and notification via `notify::property-name` signals.
- **ABI stability**: All derivable class structs must include `gpointer padding[7]` for
  future virtual method additions. New virtual methods consume padding slots from the end
  (padding[6] first, then [5], etc.) — this allows library updates without recompiling
  subclasses.

These patterns are what allow the reference projects to scale to 50-70+ modules and
55K+ lines of code while remaining maintainable.

## When to Use

- Creating a new GLib/GObject C project from scratch
- User says "new project", "create project", "scaffold", "bootstrap"
- Starting a new library, CLI tool, daemon, or application using GObject
- Setting up a project with the three-file Makefile system (config.mk / rules.mk / Makefile)
- When module/plugin system scaffolding is needed

## Prerequisites

- `gcc` compiler
- `pkg-config`
- GLib 2.0 development headers (`glib2-devel` on Fedora, `libglib2.0-dev` on Debian)
- `git` (for repo initialization and submodules)
- GNU `make`
- For config system: `libyaml-devel` (yaml-0.1 pkg-config)

## Instructions

### Step 1: Gather Requirements

Collect the following parameters. Items marked with a default can be inferred if not provided.

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Project name** | Yes | — | kebab-case (e.g., `my-tool`, `bacon`, `gst`) |
| **Prefix** | Yes | — | Short UPPER prefix for macros/types (e.g., `BACON`, `GST`, `LC`, `POD`) |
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

### Step 2: Derive Naming Conventions

From the project name and prefix, derive all naming forms used throughout the templates.
**All templates below use these placeholders.**

Given project name `my-tool` and prefix `MT`:

| Placeholder | Value | Usage |
|-------------|-------|-------|
| `{project}` | `my-tool` | File names, directory name, pkg-config name |
| `{project_under}` | `my_tool` | C function prefix when prefix is multi-word |
| `{prefix}` | `mt` | C function prefix (lowercase) |
| `{PREFIX}` | `MT` | Macros, type check macros, defines |
| `{Prefix}` | `Mt` | GObject type names (PascalCase) |
| `{api_version}` | `1.0` | Soname, pkg-config version |
| `{description}` | `My Tool description` | .pc file, README |
| `{deps}` | `glib-2.0 gobject-2.0 gio-2.0` | pkg-config Requires |
| `{LIB_NAME}` | `my-tool-1.0` | Library base name |
| `{INSIDE_GUARD}` | `MT_INSIDE` | Umbrella header guard |
| `{COMPILATION_DEF}` | `MT_COMPILATION` | Compilation define |
| `{GIR_NAMESPACE}` | `MyTool` | GIR namespace (PascalCase, no separator) |

---

### Step 3: Create Directory Structure

Create the base directories. Conditionally add directories based on mode and features.

**All modes:**
```
{project}/
├── src/
│   └── core/
├── tests/
├── docs/
```

**If build mode is `library` or `both`:**
No additional src/ subdirectories needed beyond core/.

**If build mode is `executable` or `both`:**
```
├── src/main.c          (for simple projects)
```

**If module system is enabled:**
```
├── src/interfaces/
├── src/module/
├── modules/
│   └── example/
```

**If config system is enabled:**
```
├── deps/
```

**If data folder is enabled:**
```
├── data/
│   └── examples/
```

**If examples directory is enabled (library projects):**
```
├── examples/
```

**If container support is enabled:**
```
├── container/
```

Run:
```bash
mkdir -p {project}/src/core {project}/tests {project}/docs
# Add conditional directories as needed per the above
```

---

### Step 4: Generate `config.mk`

Read [step-4-generate-config-mk.md](references/step-4-generate-config-mk.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 5: Generate `rules.mk`

Read [step-5-generate-rules-mk.md](references/step-5-generate-rules-mk.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 6: Generate `Makefile`

Read [step-6-generate-makefile.md](references/step-6-generate-makefile.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 7: Generate `src/` Boilerplate Files

#### 7a. Umbrella Header — `src/{project}.h`

Read [7a-umbrella-header-src-project-h.md](references/7a-umbrella-header-src-project-h.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7b. Types Header — `src/{project}-types.h`

Read [7b-types-header-src-project-types-h.md](references/7b-types-header-src-project-types-h.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7c. Error Header — `src/{project}-error.h`

Read [7c-error-header-src-project-error-h.md](references/7c-error-header-src-project-error-h.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7d. Error Source — `src/{project}-types.c`

Read [7d-error-source-src-project-types-c.md](references/7d-error-source-src-project-types-c.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7e. Version Header Template — `src/{project}-version.h.in`

Read [7e-version-header-template-src-project-version-h-in.md](references/7e-version-header-template-src-project-version-h-in.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7f. Initial Core Type — `src/core/{project}-app.h`

Read [7f-initial-core-type-src-core-project-app-h.md](references/7f-initial-core-type-src-core-project-app-h.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7g. Initial Core Type Source — `src/core/{project}-app.c`

Read [7g-initial-core-type-source-src-core-project-app-c.md](references/7g-initial-core-type-source-src-core-project-app-c.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 7h. Boxed Type Example (optional, recommended)

Read [7h-boxed-type-example-optional-recommended.md](references/7h-boxed-type-example-optional-recommended.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 8: Generate `src/main.c` (executable and both modes only)

Read [step-8-generate-src-main-c-executable-and-both-modes-only.md](references/step-8-generate-src-main-c-executable-and-both-modes-only.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 9: Generate Module System (if enabled)

#### 9a. Module Base Class Header — `src/module/{project}-module.h`

Read [9a-module-base-class-header-src-module-project-module-h.md](references/9a-module-base-class-header-src-module-project-module-h.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 9b. Module Base Class Source — `src/module/{project}-module.c`

Read [9b-module-base-class-source-src-module-project-module-c.md](references/9b-module-base-class-source-src-module-project-module-c.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 9c. Module Manager

Read [9c-module-manager.md](references/9c-module-manager.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 9d. Sample Interface — `src/interfaces/{project}-example-hook.h`

Read [9d-sample-interface-src-interfaces-project-example-hook-h.md](references/9d-sample-interface-src-interfaces-project-example-hook-h.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### 9e. Sample Module — `modules/example/`

Read [9e-sample-module-modules-example.md](references/9e-sample-module-modules-example.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 10: Generate Test Scaffold

Read [step-10-generate-test-scaffold.md](references/step-10-generate-test-scaffold.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 11: Generate `data/` Contents (if data folder enabled)

#### `data/default-config.yaml`

Read [data-default-config-yaml.md](references/data-default-config-yaml.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `data/default-config.c` (if config system enabled)

Read [data-default-config-c-if-config-system-enabled.md](references/data-default-config-c-if-config-system-enabled.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 12: Generate `docs/` Scaffold

#### `docs/README.md`

Read [docs-readme-md.md](references/docs-readme-md.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `docs/architecture.md`

Read [docs-architecture-md.md](references/docs-architecture-md.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `docs/building.md`

Read [docs-building-md.md](references/docs-building-md.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 13: Generate Root Files

#### `{project}-{api_version}.pc.in` (library and both modes)

Read [project-api-version-pc-in-library-and-both-modes.md](references/project-api-version-pc-in-library-and-both-modes.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `LICENSE`

Read [license.md](references/license.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `README.md`

Read [readme-md.md](references/readme-md.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `CLAUDE.md`

Read [claude-md.md](references/claude-md.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `.gitignore`

Read [gitignore.md](references/gitignore.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `.gitmodules` (if config system enabled)

Read [gitmodules-if-config-system-enabled.md](references/gitmodules-if-config-system-enabled.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 13b: Generate Container Support (if enabled)

#### `Containerfile`

Read [containerfile.md](references/containerfile.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `.containerignore`

Read [containerignore.md](references/containerignore.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Step 14: Initialize Git and Submodules

```bash
cd {project}
git init
git checkout -b master

# If config system enabled, add submodules
git submodule add git@gitlab.com:zachpodbielniak/crispy.git deps/crispy
git submodule add git@gitlab.com:copyleft-games/yaml-glib deps/yaml-glib

git add -A
git commit -m "feat: initial project scaffold"
```

If a git remote was provided:
```bash
git remote add origin {remote_url}
```

---

## Output Format

### Library-only mode generates:

```
{project}/
├── src/{project}.h
├── src/{project}-types.h
├── src/{project}-types.c
├── src/{project}-error.h
├── src/{project}-version.h.in
├── src/core/{project}-app.h
├── src/core/{project}-app.c
├── tests/test-app.c
├── docs/README.md
├── docs/architecture.md
├── docs/building.md
├── config.mk
├── rules.mk
├── Makefile
├── {project}-{api_version}.pc.in
├── LICENSE
├── README.md
├── CLAUDE.md
└── .gitignore
```

### Both mode + modules + config generates:

```
{project}/
├── src/{project}.h
├── src/{project}-types.h
├── src/{project}-types.c
├── src/{project}-error.h
├── src/{project}-version.h.in
├── src/main.c
├── src/core/{project}-app.h
├── src/core/{project}-app.c
├── src/interfaces/{project}-example-hook.h
├── src/interfaces/{project}-example-hook.c
├── src/module/{project}-module.h
├── src/module/{project}-module.c
├── src/module/{project}-module-manager.h
├── src/module/{project}-module-manager.c
├── modules/example/Makefile
├── modules/example/{project}-example-module.c
├── tests/test-app.c
├── deps/crispy/                (submodule)
├── deps/yaml-glib/             (submodule)
├── data/default-config.yaml
├── data/default-config.c
├── data/examples/.gitkeep
├── docs/README.md
├── docs/architecture.md
├── docs/building.md
├── config.mk
├── rules.mk
├── Makefile
├── {project}-{api_version}.pc.in
├── .gitmodules
├── LICENSE
├── README.md
├── CLAUDE.md
└── .gitignore
```

---

## Examples

### Example 1: Library-only project

**Input:** "Create a new GObject library called `libhyacinth` with prefix `HY`, API version 1.0,
depends on glib-2.0 and gobject-2.0, no modules, no config system."

**Parameters:**
- Project name: `libhyacinth`
- Prefix: `HY` / `Hy` / `hy`
- Build mode: `library`
- API version: `1.0`
- Deps: `glib-2.0 gobject-2.0`
- Modules: no
- Config: no

**Result:** Creates a project with `libhyacinth-1.0.so`, `libhyacinth-1.0.a`,
`libhyacinth-1.0.pc`, umbrella header `libhyacinth.h`, one `HyApp` type in
`src/core/`, and a test file. No `main.c`, no `deps/`, no `data/`.

### Example 2: Full application with modules and config

**Input:** "Create a project called `falcon` with prefix `FALCON`, build both library and
executable, with module system and config system, depends on glib-2.0, gobject-2.0,
gio-2.0, and gmodule-2.0."

**Parameters:**
- Project name: `falcon`
- Prefix: `FALCON` / `Falcon` / `falcon`
- Build mode: `both`
- API version: `1.0`
- Deps: `glib-2.0 gobject-2.0 gio-2.0 gmodule-2.0`
- Modules: yes
- Config: yes

**Result:** Full project with `libfalcon-1.0.so`, `falcon` executable, module system
(`FalconModule` base class, `FalconModuleManager`, example hook interface, example module
in `modules/example/`), config system (`deps/crispy`, `deps/yaml-glib`,
`data/default-config.yaml`, `data/default-config.c`), and all infrastructure files.

---

## Constraints

### Code Style
- Never use `//` comments — always `/* */`
- Always use gnu89 (`-std=gnu89`), TAB indentation (4-space width)
- Default git branch is always `master`
- License is always AGPL-3.0-or-later unless the user explicitly specifies otherwise
- Always include the `{PREFIX}_INSIDE` / `{PREFIX}_COMPILATION` header guard pattern
- All public headers must use the `#if !defined(...INSIDE) && !defined(...COMPILATION)` guard
- Private headers (suffixed `-private.h`) are NOT installed

### GObject Type Design
- **Prefer derivable types** (`G_DECLARE_DERIVABLE_TYPE` with `G_DEFINE_TYPE_WITH_PRIVATE`) for any type that others may need to extend — this includes base classes, core application types, and service types. Use `G_DECLARE_FINAL_TYPE` only for concrete leaf types (e.g., a specific module implementation, a specific command handler).
- **Use GInterfaces** for cross-cutting behavior: if two or more unrelated types need the same capability, define a GInterface — do not force a shared base class. Interfaces are the primary extensibility mechanism for the module system.
- **Use GObject signals** on any type that emits events. Signals decouple the emitter from consumers. Define them in `class_init` with `g_signal_new()` and include class handler slots in the class struct for subclass overrides.
- **Use boxed types** (`G_DEFINE_BOXED_TYPE`) for lightweight value types: messages, tokens, results, configuration entries, keys. Place them in `src/boxed/`. Boxed types are cheaper than GObject and work with `g_autoptr()`, GValue, signals, and GObject Introspection.
- **Use GObject properties** for introspectable configuration on types. Prefer `g_param_spec_*` with `G_PARAM_READABLE`/`G_PARAM_READWRITE` and `G_PARAM_STATIC_STRINGS`. Notify via `g_object_notify_by_pspec()`.
- **ABI stability**: All derivable class structs must include `gpointer padding[7]`. New virtual methods consume padding from the end (padding[6] first, then [5], etc.) — this lets the library add virtual methods without breaking existing compiled subclasses.
- **All enum types used in signals, properties, or GIR** should be registered with `G_DEFINE_ENUM_TYPE` or equivalent, not left as plain C enums.

### Build System
- No wildcards in Makefile source file lists — list each `.c` file explicitly
- Always use `$(DESTDIR)` prefix in installation targets
- Always auto-detect lib vs lib64 for LIBDIR
- Always use `Containerfile` (not `Dockerfile`), `podman` (not `docker`)
- Never include the generated `{project}-version.h` in the repo — only the `.h.in` template
- Git submodules always go in `deps/`
- Module entry point is always `G_MODULE_EXPORT GType {prefix}_module_register(void)`
- Always include `--version` and `--license` CLI options for executables
- Always include `-h`/`--help` (automatic via GOptionContext)

### Related Skills
- Reference `skill-gobject-type` for full derivable, final, and boxed type templates
- Reference `skill-gobject-interface` for full GInterface templates
- Reference `skill-gtest-scaffold` for additional test patterns (signal testing, property testing, boxed type testing)
- Reference `skill-makefile-template` for Makefile convention details
