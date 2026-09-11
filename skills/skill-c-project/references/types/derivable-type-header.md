#### Derivable Type Header

For derivable types, the class struct is declared in the header with virtual methods and padding:

```c
#ifndef BACON_COMMAND_H
#define BACON_COMMAND_H

#if !defined(BACON_INSIDE) && !defined(BACON_COMPILATION)
#error "Only <bacon.h> can be included directly."
#endif

#include <glib-object.h>

G_BEGIN_DECLS

#define BACON_TYPE_COMMAND (bacon_command_get_type())

G_DECLARE_DERIVABLE_TYPE(BaconCommand, bacon_command, BACON, COMMAND, GObject)

/**
 * BaconCommandClass:
 * @parent_class: the parent class
 * @run: execute the command
 * @get_name: return the command name
 * @padding: reserved for future virtual methods
 *
 * The virtual function table for #BaconCommand.
 */
struct _BaconCommandClass
{
	GObjectClass parent_class;

	/* virtual methods */
	gint          (*run)       (BaconCommand  *self,
	                            gint           argc,
	                            gchar        **argv,
	                            GError       **error);

	const gchar * (*get_name)  (BaconCommand  *self);

	/*< private >*/
	gpointer padding[8];
};

/**
 * bacon_command_run:
 * @self: a #BaconCommand
 * @argc: argument count
 * @argv: (array length=argc) (nullable): arguments
 * @error: (out) (optional): return location for an error
 *
 * Dispatches execution to the concrete command.
 *
 * Returns: the command exit status
 */
gint
bacon_command_run(BaconCommand  *self,
                  gint           argc,
                  gchar        **argv,
                  GError       **error);

/**
 * bacon_command_get_name:
 * @self: a #BaconCommand
 *
 * Returns the command's borrowed display name.
 *
 * Returns: (transfer none): the command name
 */
const gchar *
bacon_command_get_name(BaconCommand *self);

G_END_DECLS

#endif /* BACON_COMMAND_H */
```
