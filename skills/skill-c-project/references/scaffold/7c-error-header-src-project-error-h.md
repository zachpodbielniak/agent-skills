#### 7c. Error Header — `src/{project}-error.h`

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-error.h - Error domain and codes */

#ifndef {PREFIX}_ERROR_H
#define {PREFIX}_ERROR_H

#if !defined({PREFIX}_INSIDE) && !defined({PREFIX}_COMPILATION)
#error "Only <{project}.h> can be included directly."
#endif

#include <glib.h>

G_BEGIN_DECLS

/**
 * {PREFIX}_ERROR:
 *
 * Error domain for {project} operations.
 * Errors in this domain will be from the #{Prefix}Error enumeration.
 */
#define {PREFIX}_ERROR ({prefix}_error_quark())

GQuark {prefix}_error_quark (void);

/**
 * {Prefix}Error:
 * @{PREFIX}_ERROR_CONFIG_PARSE: Failed to parse configuration file.
 * @{PREFIX}_ERROR_CONFIG_INVALID: Configuration value is invalid.
 * @{PREFIX}_ERROR_GENERAL: General error.
 *
 * Error codes for the %{PREFIX}_ERROR domain.
 * Add new codes organized by subsystem as the project grows.
 */
typedef enum
{
    {PREFIX}_ERROR_CONFIG_PARSE = 1,
    {PREFIX}_ERROR_CONFIG_INVALID,
    {PREFIX}_ERROR_GENERAL,
    /* [IF module system enabled] */
    {PREFIX}_ERROR_MODULE_LOAD,
    {PREFIX}_ERROR_MODULE_SYMBOL,
    {PREFIX}_ERROR_MODULE_TYPE,
    {PREFIX}_ERROR_MODULE_REGISTER,
} {Prefix}Error;

G_END_DECLS

#endif /* {PREFIX}_ERROR_H */
```
