#### 7b. Types Header — `src/{project}-types.h`

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-types.h - Forward declarations and common types */

#ifndef {PREFIX}_TYPES_H
#define {PREFIX}_TYPES_H

#if !defined({PREFIX}_INSIDE) && !defined({PREFIX}_COMPILATION)
#error "Only <{project}.h> can be included directly."
#endif

#include <glib.h>
#include <glib-object.h>

G_BEGIN_DECLS

/* ---- Final type forward declarations ---- */

typedef struct _{Prefix}App         {Prefix}App;
typedef struct _{Prefix}AppClass    {Prefix}AppClass;

/* ---- Boxed type forward declarations ---- */
/* Add boxed types here as the project grows (see src/boxed/) */

/* [IF module system enabled] */
/* ---- Interface forward declarations ---- */

typedef struct _{Prefix}ExampleHook           {Prefix}ExampleHook;
typedef struct _{Prefix}ExampleHookInterface  {Prefix}ExampleHookInterface;

/* ---- Module forward declarations (derivable) ---- */

typedef struct _{Prefix}Module          {Prefix}Module;
typedef struct _{Prefix}ModuleClass     {Prefix}ModuleClass;

/* ---- Module manager ---- */

typedef struct _{Prefix}ModuleManager   {Prefix}ModuleManager;
/* [END IF module system] */

G_END_DECLS

#endif /* {PREFIX}_TYPES_H */
```
