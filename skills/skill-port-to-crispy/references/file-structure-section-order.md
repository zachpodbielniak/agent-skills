### File Structure (Section Order)

Every crispy C file follows this exact section order:

1. `#!/usr/bin/env crispy` + `CRISPY_PARAMS`
2. License/copyright comment block
3. `#include` directives (library headers, then glib, then stdlib)
4. Section separator: `/* === Constants === */`
5. `static const` values and `#define` constants
6. Sentinel-terminated string arrays (`static const gchar *ITEMS[] = { ..., NULL }`)
7. Registry structs and static registry arrays (sentinel-terminated)
8. Enums with `_from_string()` converter functions
9. Forward declarations: `typedef struct _FooBar FooBar;`
10. Struct definitions with doc comments
11. Cleanup functions + `G_DEFINE_AUTOPTR_CLEANUP_FUNC`
12. Static globals (e.g., `static gboolean g_no_color = FALSE;`)
13. Utility/helper functions (prefixed with `_`)
14. Core implementation functions
15. Subcommand handler functions
16. Dispatch table (sentinel-terminated)
17. Usage printer
18. `main()` with two-pass argument parsing
