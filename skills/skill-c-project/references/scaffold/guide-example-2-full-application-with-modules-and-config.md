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
