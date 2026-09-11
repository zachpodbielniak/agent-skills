#### `data/default-config.c` (if config system enabled)

```c
/*
 * {project} - Default C Configuration
 *
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Install: cp default-config.c ~/.config/{project}/config.c
 * Auto-compile: {project} (compiles with content-hash caching via crispy)
 *
 * The CRISPY_PARAMS define below is optional. If present, the
 * config compiler extracts it and passes the value as extra flags
 * to gcc.
 */

/* #define CRISPY_PARAMS "-I/custom/path -lmylib" */

#include <{project}/{project}.h>

/*
 * {prefix}_config_init:
 *
 * Entry point called after YAML config is loaded.
 * Any values set here override YAML. You have full access
 * to all GObject APIs and any library you link against.
 *
 * Returns: TRUE on success, FALSE to fall back to YAML-only config.
 */
G_MODULE_EXPORT gboolean
{prefix}_config_init(void)
{
    /* Override YAML settings here using C logic */
    /* Example:
     *   if (g_file_test("/path/to/something", G_FILE_TEST_EXISTS))
     *       {prefix}_config_set_value(config, "key", "value");
     */

    return TRUE;
}
```

Create `data/examples/.gitkeep` as an empty file.

---
