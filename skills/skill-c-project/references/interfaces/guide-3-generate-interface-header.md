### 3. Generate Interface Header

```c
#ifndef BACON_EXECUTABLE_H
#define BACON_EXECUTABLE_H

#if !defined(BACON_INSIDE) && !defined(BACON_COMPILATION)
#error "Only <bacon.h> can be included directly."
#endif

#include <glib-object.h>
#include <gio/gio.h>

G_BEGIN_DECLS

#define BACON_TYPE_EXECUTABLE (bacon_executable_get_type())

G_DECLARE_INTERFACE(BaconExecutable, bacon_executable, BACON, EXECUTABLE, GObject)

/**
 * BaconExecutableInterface:
 * @parent_iface: the parent interface
 * @execute: runs the executable with the given arguments
 * @get_name: returns the canonical name of this executable
 * @get_description: returns a human-readable description
 *
 * The virtual function table for the #BaconExecutable interface.
 */
struct _BaconExecutableInterface
{
	GTypeInterface parent_iface;

	/* virtual methods */
	gint          (*execute)         (BaconExecutable  *self,
	                                  gint              argc,
	                                  gchar           **argv,
	                                  GError          **error);

	const gchar * (*get_name)        (BaconExecutable  *self);
	const gchar * (*get_description) (BaconExecutable  *self);
};

/**
 * bacon_executable_execute:
 * @self: a #BaconExecutable
 * @argc: argument count
 * @argv: (array length=argc): argument vector
 * @error: (nullable): return location for a #GError
 *
 * Runs the executable with the given arguments.
 *
 * Returns: the exit code (0 for success)
 */
gint
bacon_executable_execute(BaconExecutable  *self,
                         gint              argc,
                         gchar           **argv,
                         GError          **error);

/**
 * bacon_executable_get_name:
 * @self: a #BaconExecutable
 *
 * Returns the canonical name of this executable.
 *
 * Returns: (transfer none): the name string
 */
const gchar *
bacon_executable_get_name(BaconExecutable *self);

/**
 * bacon_executable_get_description:
 * @self: a #BaconExecutable
 *
 * Returns a human-readable description of this executable.
 *
 * Returns: (transfer none): the description string
 */
const gchar *
bacon_executable_get_description(BaconExecutable *self);

G_END_DECLS

#endif /* BACON_EXECUTABLE_H */
```

**Key patterns:**
- `G_DECLARE_INTERFACE(Type, type_func, NS, NAME, PrerequisiteType)` — the 5th argument is the prerequisite (usually `GObject`)
- `struct _BaconExecutableInterface` contains `GTypeInterface parent_iface` as its first member
- Virtual methods are function pointers in the struct
- Public wrappers are declared below the struct
- Padding (`gpointer _reserved[N]`) is optional but recommended for ABI stability
