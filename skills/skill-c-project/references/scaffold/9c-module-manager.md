#### 9c. Module Manager

Generate `src/module/{project}-module-manager.h` and `.c` following the pattern
from `bacon/src/module/bacon-module-manager.h`. The manager should:

- Be a final GObject type
- Load `.so` files from a directory using `g_module_open()`
- Look for the symbol `{prefix}_module_register` which returns a `GType`
- Instantiate the module, register it, auto-detect interfaces via `g_type_is_a()`
- Provide `load_from_directory()`, `register()`, `unregister()`, `activate_all()`, `deactivate_all()`

Refer to [type patterns](../types/index.md) for the full GObject boilerplate pattern.
