#### Derivable Type Source

```c
G_DEFINE_ABSTRACT_TYPE_WITH_CODE(BaconCommand, bacon_command, G_TYPE_OBJECT,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE,
                          bacon_command_executable_iface_init))

static gint
bacon_command_real_run(BaconCommand  *self,
                      gint           argc,
                      gchar        **argv,
                      GError       **error)
{
	(void)self;
	(void)argc;
	(void)argv;
	(void)error;
	return 1;
}

static void
bacon_command_class_init(BaconCommandClass *klass)
{
	klass->run      = bacon_command_real_run;
	klass->get_name = bacon_command_real_get_name;
}

static void
bacon_command_init(BaconCommand *self)
{
	(void)self;
}

gint
bacon_command_run(BaconCommand  *self,
                 gint           argc,
                 gchar        **argv,
                 GError       **error)
{
	BaconCommandClass *klass;

	g_return_val_if_fail(BACON_IS_COMMAND(self), 1);
	g_return_val_if_fail(error == NULL || *error == NULL, 1);

	klass = BACON_COMMAND_GET_CLASS(self);
	g_return_val_if_fail(klass->run != NULL, 1);

	return klass->run(self, argc, argv, error);
}
```
