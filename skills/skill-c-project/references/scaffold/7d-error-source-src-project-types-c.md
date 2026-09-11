#### 7d. Error Source — `src/{project}-types.c`

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-types.c - Error quark and common type registration */

#ifndef {PREFIX}_COMPILATION
#define {PREFIX}_COMPILATION
#endif
#include "{project}.h"

/**
 * {prefix}_error_quark:
 *
 * Returns the #GQuark for the {project} error domain.
 *
 * Returns: the error quark
 */
GQuark
{prefix}_error_quark(void)
{
    return g_quark_from_static_string("{project}-error-quark");
}
```
