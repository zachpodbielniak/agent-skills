### 6. Implementing the Interface in a Concrete Type

Show the user how to implement the interface in a concrete GObject:

```c
/* Forward declare the iface_init function */
static void my_type_executable_iface_init(BaconExecutableInterface *iface);

/* Use G_DEFINE_FINAL_TYPE_WITH_CODE for interface registration */
G_DEFINE_FINAL_TYPE_WITH_CODE(MyType, my_type, G_TYPE_OBJECT,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE,
                          my_type_executable_iface_init))

/* Implement each virtual method */
static gint
my_type_execute(BaconExecutable  *executable,
                gint              argc,
                gchar           **argv,
                GError          **error)
{
	MyType *self;

	self = MY_TYPE(executable);
	/* ... implementation ... */
	return 0;
}

static const gchar *
my_type_get_name(BaconExecutable *executable)
{
	(void)executable;
	return "my-type";
}

static const gchar *
my_type_get_description(BaconExecutable *executable)
{
	(void)executable;
	return "Example implementation";
}

/* Wire up the vtable */
static void
my_type_executable_iface_init(BaconExecutableInterface *iface)
{
	iface->execute         = my_type_execute;
	iface->get_name        = my_type_get_name;
	iface->get_description = my_type_get_description;
}
```

**For derivable (abstract) types implementing interfaces:**

```c
G_DEFINE_ABSTRACT_TYPE_WITH_CODE(BaconCommand, bacon_command, G_TYPE_OBJECT,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE,
                          bacon_command_executable_iface_init))
```

**For multiple interfaces:**

```c
G_DEFINE_FINAL_TYPE_WITH_CODE(MyType, my_type, G_TYPE_OBJECT,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE,
                          my_type_executable_iface_init)
    G_IMPLEMENT_INTERFACE(BACON_TYPE_COMPLETABLE,
                          my_type_completable_iface_init))
```
