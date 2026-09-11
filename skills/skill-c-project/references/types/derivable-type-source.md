#### Derivable type source

This abstract base defines a subclass contract. Combine it with the derivable header; interface implementation is a separate optional pattern and must supply its interface initializer when selected.

```c
#ifndef BACON_COMPILATION
#define BACON_COMPILATION
#endif
#include "bacon-command.h"

G_DEFINE_ABSTRACT_TYPE(BaconCommand, bacon_command, G_TYPE_OBJECT)

/* Default behavior reports failure until a concrete command implements it. */
static gint
bacon_command_real_run(BaconCommand *self, gint argc,
                       gchar **argv, GError **error)
{
	(void)self;
	(void)argc;
	(void)argv;
	(void)error;
	return 1;
}

static const gchar *
bacon_command_real_get_name(BaconCommand *self)
{
	/* The type name is borrowed from GType and remains valid. */
	return G_OBJECT_TYPE_NAME(self);
}

static void
bacon_command_class_init(BaconCommandClass *klass)
{
	/* Install defaults so every public wrapper has defined behavior. */
	klass->run = bacon_command_real_run;
	klass->get_name = bacon_command_real_get_name;
}

static void
bacon_command_init(BaconCommand *self)
{
	/* No instance data belongs to this minimal abstract base. */
	(void)self;
}

gint
bacon_command_run(BaconCommand *self, gint argc,
                  gchar **argv, GError **error)
{
	BaconCommandClass *klass;

	/* Validate the caller contract before dispatching to the subclass. */
	g_return_val_if_fail(BACON_IS_COMMAND(self), 1);
	g_return_val_if_fail(error == NULL || *error == NULL, 1);
	klass = BACON_COMMAND_GET_CLASS(self);
	g_return_val_if_fail(klass->run != NULL, 1);
	return klass->run(self, argc, argv, error);
}

const gchar *
bacon_command_get_name(BaconCommand *self)
{
	BaconCommandClass *klass;

	/* Return the subclass's borrowed name, without taking ownership. */
	g_return_val_if_fail(BACON_IS_COMMAND(self), NULL);
	klass = BACON_COMMAND_GET_CLASS(self);
	g_return_val_if_fail(klass->get_name != NULL, NULL);
	return klass->get_name(self);
}
```
