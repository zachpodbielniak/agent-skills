#### 7f. Initial Core Type — `src/core/{project}-app.h`

Generate the initial core type using conventions from [type patterns](../types/index.md).
This is a **derivable** GObject type — derivable so it can be extended later.
It includes example signals (`started`, `stopped`) to demonstrate the signal
pattern that all event-emitting types should follow.

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-app.h - Main application object */

#ifndef {PREFIX}_APP_H
#define {PREFIX}_APP_H

#if !defined({PREFIX}_INSIDE) && !defined({PREFIX}_COMPILATION)
#error "Only <{project}.h> can be included directly."
#endif

#include <glib-object.h>

G_BEGIN_DECLS

#define {PREFIX}_TYPE_APP ({prefix}_app_get_type())

/*
 * Derivable type — allows subclassing for specialized applications.
 * Use G_DECLARE_FINAL_TYPE only for leaf types that will never be subclassed.
 */
G_DECLARE_DERIVABLE_TYPE({Prefix}App, {prefix}_app, {PREFIX}, APP, GObject)

/**
 * {Prefix}AppClass:
 * @parent_class: the parent class
 * @started: class handler for the #started signal
 * @stopped: class handler for the #stopped signal
 * @padding: reserved class slots; consume slots without changing the offsets
 *           of existing virtual methods or the published class size
 * Virtual function table for #{Prefix}App. Subclasses can override
 * the signal class handlers to customize lifecycle behavior.
 */
struct _{Prefix}AppClass
{
    GObjectClass parent_class;

    /* signals */
    void (*started) ({Prefix}App *self);
    void (*stopped) ({Prefix}App *self);

    /*< private >*/
    gpointer padding[7];
};

/**
 * {prefix}_app_new:
 *
 * Creates a new #{Prefix}App instance.
 *
 * Returns: (transfer full): a new #{Prefix}App
 */
{Prefix}App *{prefix}_app_new (void);

/**
 * {prefix}_app_start:
 * @self: a #{Prefix}App
 *
 * Starts the application. Emits the #{Prefix}App::started signal.
 */
void {prefix}_app_start ({Prefix}App *self);

/**
 * {prefix}_app_stop:
 * @self: a #{Prefix}App
 *
 * Stops the application. Emits the #{Prefix}App::stopped signal.
 */
void {prefix}_app_stop ({Prefix}App *self);

G_END_DECLS

#endif /* {PREFIX}_APP_H */
```
