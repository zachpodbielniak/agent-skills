#### 9a. Module Base Class Header — `src/module/{project}-module.h`

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-module.h - Abstract base class for all modules */

#ifndef {PREFIX}_MODULE_H
#define {PREFIX}_MODULE_H

#if !defined({PREFIX}_INSIDE) && !defined({PREFIX}_COMPILATION)
#error "Only <{project}.h> can be included directly."
#endif

#include <glib-object.h>

G_BEGIN_DECLS

#define {PREFIX}_TYPE_MODULE ({prefix}_module_get_type())

G_DECLARE_DERIVABLE_TYPE({Prefix}Module, {prefix}_module, {PREFIX}, MODULE, GObject)

/**
 * {Prefix}ModulePriority:
 * @{PREFIX}_MODULE_PRIORITY_FIRST: Run before all other modules.
 * @{PREFIX}_MODULE_PRIORITY_HIGH: Run early in the hook chain.
 * @{PREFIX}_MODULE_PRIORITY_NORMAL: Default priority.
 * @{PREFIX}_MODULE_PRIORITY_LOW: Run late in the hook chain.
 * @{PREFIX}_MODULE_PRIORITY_LAST: Run after all other modules.
 *
 * Well-known priority values for module ordering. Lower numeric
 * values run first.
 */
typedef enum
{
    {PREFIX}_MODULE_PRIORITY_FIRST  = -1000,
    {PREFIX}_MODULE_PRIORITY_HIGH   = -500,
    {PREFIX}_MODULE_PRIORITY_NORMAL = 0,
    {PREFIX}_MODULE_PRIORITY_LOW    = 500,
    {PREFIX}_MODULE_PRIORITY_LAST   = 1000
} {Prefix}ModulePriority;

/**
 * {Prefix}ModuleClass:
 * @parent_class: the parent class
 * @activate: called when the module is activated; return %TRUE on success
 * @deactivate: called when the module is deactivated
 * @get_name: return the module's human-readable name
 * @get_description: return a short description of the module
 * @configure: apply a configuration blob to the module
 * @padding: reserved for future virtual methods — new virtuals consume
 *           slots while preserving the offsets of existing virtual methods
 *           to maintain ABI stability without recompiling modules
 *
 * The virtual function table for #{Prefix}Module.
 */
struct _{Prefix}ModuleClass
{
    GObjectClass parent_class;

    /* virtual methods */
    gboolean     (*activate)        ({Prefix}Module *self);
    void         (*deactivate)      ({Prefix}Module *self);
    const gchar *(*get_name)        ({Prefix}Module *self);
    const gchar *(*get_description) ({Prefix}Module *self);
    void         (*configure)       ({Prefix}Module *self,
                                     gpointer       config);

    /*< private >*/
    gpointer padding[7];
};

gboolean     {prefix}_module_activate        ({Prefix}Module *self);
void         {prefix}_module_deactivate      ({Prefix}Module *self);
const gchar *{prefix}_module_get_name        ({Prefix}Module *self);
const gchar *{prefix}_module_get_description ({Prefix}Module *self);
void         {prefix}_module_configure       ({Prefix}Module *self,
                                              gpointer       config);
gint         {prefix}_module_get_priority    ({Prefix}Module *self);
void         {prefix}_module_set_priority    ({Prefix}Module *self,
                                              gint           priority);
gboolean     {prefix}_module_is_active       ({Prefix}Module *self);

G_END_DECLS

#endif /* {PREFIX}_MODULE_H */
```
