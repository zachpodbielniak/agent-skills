### Step 8: Generate `src/main.c` (executable and both modes only)

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* main.c - {project} entry point */

#ifndef {PREFIX}_COMPILATION
#define {PREFIX}_COMPILATION
#endif

#include <glib.h>
#include <glib-object.h>
#include <stdio.h>
#include <stdlib.h>

#include "{project}-types.h"
#include "{project}-version.h"
#include "core/{project}-app.h"
/* [IF module system enabled] */
#include "module/{project}-module-manager.h"

/* Version info */
#ifndef {PREFIX}_VERSION
#define {PREFIX}_VERSION "0.1.0"
#endif

/* --- Command-line option variables --- */

static gboolean opt_version = FALSE;
static gboolean opt_license = FALSE;
/* [IF config system enabled] */
static gchar *opt_config = NULL;
/* [IF module system enabled] */
static gchar *opt_module_dir = NULL;

static GOptionEntry option_entries[] = {
    {
        "version", 'v', 0, G_OPTION_ARG_NONE, &opt_version,
        "Show version", NULL
    },
    {
        "license", 0, 0, G_OPTION_ARG_NONE, &opt_license,
        "Show license", NULL
    },
    /* [IF config system enabled] */
    {
        "config", 'c', 0, G_OPTION_ARG_STRING, &opt_config,
        "Configuration file path", "PATH"
    },
    /* [IF module system enabled] */
    {
        "module-dir", 'M', 0, G_OPTION_ARG_STRING, &opt_module_dir,
        "Add module search path", "PATH"
    },
    { NULL }
};

static void
print_license(void)
{
    g_print(
        "{project} - {description}\n"
        "Copyright (C) {year}\n"
        "\n"
        "This program is free software: you can redistribute it and/or modify\n"
        "it under the terms of the GNU Affero General Public License as published by\n"
        "the Free Software Foundation, either version 3 of the License, or\n"
        "(at your option) any later version.\n"
        "\n"
        "This program is distributed in the hope that it will be useful,\n"
        "but WITHOUT ANY WARRANTY; without even the implied warranty of\n"
        "MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the\n"
        "GNU Affero General Public License for more details.\n"
        "\n"
        "You should have received a copy of the GNU Affero General Public License\n"
        "along with this program. If not, see <https://www.gnu.org/licenses/>.\n"
    );
}

int
main(
    int     argc,
    char  **argv
){
    g_autoptr(GOptionContext) context = NULL;
    g_autoptr(GError) error = NULL;
    g_autoptr({Prefix}App) app = NULL;

    context = g_option_context_new("- {description}");
    g_option_context_add_main_entries(context, option_entries, NULL);

    if (!g_option_context_parse(context, &argc, &argv, &error)) {
        g_printerr("Option parsing failed: %s\n", error->message);
        return 1;
    }

    if (opt_version) {
        g_print("{project} %s\n", {PREFIX}_VERSION);
        return 0;
    }

    if (opt_license) {
        print_license();
        return 0;
    }

    /* Create main application object */
    app = {prefix}_app_new();

    /* TODO: Initialize configuration, modules, and main loop */

    return 0;
}
```

---
