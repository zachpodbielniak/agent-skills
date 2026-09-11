#### Final Type Header

```c
#ifndef BACON_SHELL_H
#define BACON_SHELL_H

#if !defined(BACON_INSIDE) && !defined(BACON_COMPILATION)
#error "Only <bacon.h> can be included directly."
#endif

#include <glib-object.h>

G_BEGIN_DECLS

#define BACON_TYPE_SHELL (bacon_shell_get_type())

G_DECLARE_FINAL_TYPE(BaconShell, bacon_shell, BACON, SHELL, GObject)

/**
 * bacon_shell_new:
 *
 * Creates a new #BaconShell instance.
 *
 * Returns: (transfer full): a new #BaconShell
 */
BaconShell *
bacon_shell_new(void);

G_END_DECLS

#endif /* BACON_SHELL_H */
```
