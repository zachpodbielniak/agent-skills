#### 9e. Sample Module — `modules/example/`

**`modules/example/Makefile`:**
```makefile
MODULE_NAME := example
MODULE_SRC  := {project}-example-module.c

CC      ?= gcc

.PHONY: all
all: $(OUTDIR)/$(MODULE_NAME).so

$(OUTDIR)/$(MODULE_NAME).so: $(MODULE_SRC)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)
```

**`modules/example/{project}-example-module.c`:**
```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-example-module.c - Example module demonstrating the plugin system */

#include <glib-object.h>
#include <gmodule.h>
#include <{project}.h>

/* ── Type declaration ─────────────────────────────────────────────── */

#define {PREFIX}_TYPE_EXAMPLE_MODULE ({prefix}_example_module_get_type())

G_DECLARE_FINAL_TYPE({Prefix}ExampleModule, {prefix}_example_module, {PREFIX}, EXAMPLE_MODULE, {Prefix}Module)

struct _{Prefix}ExampleModule
{
    {Prefix}Module parent_instance;
};

/* ── Interface implementations ────────────────────────────────────── */

static gboolean
{prefix}_example_module_on_event(
    {Prefix}ExampleHook *hook,
    const gchar        *event_name
){
    (void)hook;
    g_message("Example module received event: %s", event_name);
    return FALSE;
}

static void
{prefix}_example_module_example_hook_init({Prefix}ExampleHookInterface *iface)
{
    iface->on_event = {prefix}_example_module_on_event;
}

/* ── GObject boilerplate ──────────────────────────────────────────── */

G_DEFINE_FINAL_TYPE_WITH_CODE({Prefix}ExampleModule, {prefix}_example_module, {PREFIX}_TYPE_MODULE,
    G_IMPLEMENT_INTERFACE({PREFIX}_TYPE_EXAMPLE_HOOK, {prefix}_example_module_example_hook_init))

static gboolean
{prefix}_example_module_activate({Prefix}Module *mod)
{
    (void)mod;
    g_message("Example module activated");
    return TRUE;
}

static void
{prefix}_example_module_deactivate({Prefix}Module *mod)
{
    (void)mod;
    g_message("Example module deactivated");
}

static const gchar *
{prefix}_example_module_get_name({Prefix}Module *mod)
{
    (void)mod;
    return "example";
}

static const gchar *
{prefix}_example_module_get_description({Prefix}Module *mod)
{
    (void)mod;
    return "Example module demonstrating the plugin system";
}

static void
{prefix}_example_module_class_init({Prefix}ExampleModuleClass *klass)
{
    {Prefix}ModuleClass *mod_class;

    mod_class = {PREFIX}_MODULE_CLASS(klass);
    mod_class->activate = {prefix}_example_module_activate;
    mod_class->deactivate = {prefix}_example_module_deactivate;
    mod_class->get_name = {prefix}_example_module_get_name;
    mod_class->get_description = {prefix}_example_module_get_description;
}

static void
{prefix}_example_module_init({Prefix}ExampleModule *self)
{
    (void)self;
}

/* ── Module entry point ───────────────────────────────────────────── */

/**
 * {prefix}_module_register:
 *
 * Entry point called by the module manager when loading this .so.
 * Returns the #GType of the module implementation.
 *
 * Returns: the #GType of #{Prefix}ExampleModule
 */
G_MODULE_EXPORT GType
{prefix}_module_register(void)
{
    return {PREFIX}_TYPE_EXAMPLE_MODULE;
}
```

---
