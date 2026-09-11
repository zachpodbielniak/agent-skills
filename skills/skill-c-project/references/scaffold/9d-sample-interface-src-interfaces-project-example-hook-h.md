#### 9d. Sample Interface — `src/interfaces/{project}-example-hook.h`

Generate a sample GInterface using conventions from [interface patterns](../interfaces/index.md).

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* {project}-example-hook.h - Example hook interface for modules */

#ifndef {PREFIX}_EXAMPLE_HOOK_H
#define {PREFIX}_EXAMPLE_HOOK_H

#if !defined({PREFIX}_INSIDE) && !defined({PREFIX}_COMPILATION)
#error "Only <{project}.h> can be included directly."
#endif

#include <glib-object.h>

G_BEGIN_DECLS

#define {PREFIX}_TYPE_EXAMPLE_HOOK ({prefix}_example_hook_get_type())

G_DECLARE_INTERFACE({Prefix}ExampleHook, {prefix}_example_hook, {PREFIX}, EXAMPLE_HOOK, GObject)

/**
 * {Prefix}ExampleHookInterface:
 * @parent_iface: parent interface
 * @on_event: called when an event occurs; return %TRUE if handled
 * @padding: reserved for future methods
 *
 * Interface for modules that want to handle example events.
 */
struct _{Prefix}ExampleHookInterface
{
    GTypeInterface parent_iface;

    gboolean (*on_event) ({Prefix}ExampleHook *self,
                          const gchar        *event_name);

    /*< private >*/
    gpointer padding[3];
};

gboolean {prefix}_example_hook_on_event ({Prefix}ExampleHook *self,
                                         const gchar        *event_name);

G_END_DECLS

#endif /* {PREFIX}_EXAMPLE_HOOK_H */
```

Generate the corresponding `.c` file with `G_DEFINE_INTERFACE` and the public API wrapper.
