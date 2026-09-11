#### 9b. Module Base Class Source — `src/module/{project}-module.c`

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-module.c - Abstract base class for all modules */

#ifndef {PREFIX}_COMPILATION
#define {PREFIX}_COMPILATION
#endif
#include "{project}.h"

typedef struct
{
    gint     priority;
    gboolean active;
} {Prefix}ModulePrivate;

G_DEFINE_TYPE_WITH_PRIVATE({Prefix}Module, {prefix}_module, G_TYPE_OBJECT)

static void
{prefix}_module_class_init({Prefix}ModuleClass *klass)
{
    (void)klass;
}

static void
{prefix}_module_init({Prefix}Module *self)
{
    {Prefix}ModulePrivate *priv;

    priv = {prefix}_module_get_instance_private(self);
    priv->priority = {PREFIX}_MODULE_PRIORITY_NORMAL;
    priv->active = FALSE;
}

gboolean
{prefix}_module_activate({Prefix}Module *self)
{
    {Prefix}ModuleClass *klass;
    {Prefix}ModulePrivate *priv;

    g_return_val_if_fail({PREFIX}_IS_MODULE(self), FALSE);

    klass = {PREFIX}_MODULE_GET_CLASS(self);
    priv = {prefix}_module_get_instance_private(self);

    if (klass->activate && klass->activate(self)) {
        priv->active = TRUE;
        return TRUE;
    }

    return FALSE;
}

void
{prefix}_module_deactivate({Prefix}Module *self)
{
    {Prefix}ModuleClass *klass;
    {Prefix}ModulePrivate *priv;

    g_return_if_fail({PREFIX}_IS_MODULE(self));

    klass = {PREFIX}_MODULE_GET_CLASS(self);
    priv = {prefix}_module_get_instance_private(self);

    if (klass->deactivate)
        klass->deactivate(self);

    priv->active = FALSE;
}

const gchar *
{prefix}_module_get_name({Prefix}Module *self)
{
    {Prefix}ModuleClass *klass;

    g_return_val_if_fail({PREFIX}_IS_MODULE(self), NULL);

    klass = {PREFIX}_MODULE_GET_CLASS(self);
    if (klass->get_name)
        return klass->get_name(self);

    return "unnamed";
}

const gchar *
{prefix}_module_get_description({Prefix}Module *self)
{
    {Prefix}ModuleClass *klass;

    g_return_val_if_fail({PREFIX}_IS_MODULE(self), NULL);

    klass = {PREFIX}_MODULE_GET_CLASS(self);
    if (klass->get_description)
        return klass->get_description(self);

    return "";
}

void
{prefix}_module_configure(
    {Prefix}Module *self,
    gpointer       config
){
    {Prefix}ModuleClass *klass;

    g_return_if_fail({PREFIX}_IS_MODULE(self));

    klass = {PREFIX}_MODULE_GET_CLASS(self);
    if (klass->configure)
        klass->configure(self, config);
}

gint
{prefix}_module_get_priority({Prefix}Module *self)
{
    {Prefix}ModulePrivate *priv;

    g_return_val_if_fail({PREFIX}_IS_MODULE(self), 0);

    priv = {prefix}_module_get_instance_private(self);
    return priv->priority;
}

void
{prefix}_module_set_priority(
    {Prefix}Module *self,
    gint           priority
){
    {Prefix}ModulePrivate *priv;

    g_return_if_fail({PREFIX}_IS_MODULE(self));

    priv = {prefix}_module_get_instance_private(self);
    priv->priority = priority;
}

gboolean
{prefix}_module_is_active({Prefix}Module *self)
{
    {Prefix}ModulePrivate *priv;

    g_return_val_if_fail({PREFIX}_IS_MODULE(self), FALSE);

    priv = {prefix}_module_get_instance_private(self);
    return priv->active;
}
```
