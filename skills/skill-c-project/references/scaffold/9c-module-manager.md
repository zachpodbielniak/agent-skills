#### 9c. Module Manager

Generate `src/module/{project}-module-manager.h` and `.c` using the self-contained [module lifecycle and dispatch guide](../modules-and-plugins.md). The manager should:

- Be a final GObject type
- Load `.so` files from a directory using `g_module_open()`
- Look for the symbol `{prefix}_module_register` which returns a `GType`
- Instantiate the module, register it, auto-detect interfaces via `g_type_is_a()`
- Validate ABI, concrete type, duplicate names, dependencies, and configuration; keep static-type plugin code resident before invoking registration
- Define each hook's reduction, ordering, mutation-during-dispatch rule, and missing-method default
- Unwind partial activation, disconnect owned callbacks, and deactivate in dependency-reverse order
- Provide `load_from_directory()`, `register()`, `unregister()`, `activate_all()`, `deactivate_all()`

Refer to [type patterns](../types/index.md) for the full GObject boilerplate pattern.
