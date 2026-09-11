#### 7a. Umbrella Header — `src/{project}.h`

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}.h - Umbrella header for {description} */

#ifndef {PREFIX}_H
#define {PREFIX}_H

/**
 * SECTION:{project}
 * @title: {Prefix}
 * @short_description: {description}
 *
 * To use the library, include only this header:
 * |[<!-- language="C" -->
 * #include <{project}.h>
 * ]|
 */

#define {PREFIX}_INSIDE

/* Common types and enumerations */
#include "{project}-types.h"
#include "{project}-error.h"
#include "{project}-version.h"

/* Core types */
#include "core/{project}-app.h"

/* Boxed types — add boxed type headers here as they are created */
/* #include "boxed/{project}-result.h" */

/* [IF module system enabled] */
/* Interfaces */
#include "interfaces/{project}-example-hook.h"

/* Module system */
#include "module/{project}-module.h"
#include "module/{project}-module-manager.h"
/* [END IF module system] */

#undef {PREFIX}_INSIDE

#endif /* {PREFIX}_H */
```
