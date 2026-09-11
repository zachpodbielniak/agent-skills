#### Testing Interface Implementations

Define minimal test GObjects that implement the interface:

```c
/* Define a test type that implements the interface */
typedef struct {
	GObject parent_instance;
	gboolean was_called;
} TestExecutable;

typedef struct {
	GObjectClass parent_class;
} TestExecutableClass;

static GType test_executable_get_type(void);

static gint
test_exec_execute(BaconExecutable *self, gint argc, gchar **argv, GError **error)
{
	TestExecutable *te;

	(void)argc;
	(void)argv;
	(void)error;

	te = (TestExecutable *)self;
	te->was_called = TRUE;
	return 0;
}

static const gchar *
test_exec_get_name(BaconExecutable *self)
{
	(void)self;
	return "test-exec";
}

static const gchar *
test_exec_get_description(BaconExecutable *self)
{
	(void)self;
	return "Test executable";
}

static void
test_exec_iface_init(BaconExecutableInterface *iface)
{
	iface->execute         = test_exec_execute;
	iface->get_name        = test_exec_get_name;
	iface->get_description = test_exec_get_description;
}

static void test_executable_class_init(TestExecutableClass *klass) { (void)klass; }
static void test_executable_init(TestExecutable *self) { self->was_called = FALSE; }

G_DEFINE_TYPE_WITH_CODE(TestExecutable, test_executable, G_TYPE_OBJECT,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE, test_exec_iface_init))

/* Now test it */
static void
test_executable_interface(void)
{
	TestExecutable *te;
	gint ret;

	te = g_object_new(test_executable_get_type(), NULL);
	g_assert_true(BACON_IS_EXECUTABLE(te));
	g_assert_false(te->was_called);

	ret = bacon_executable_execute(BACON_EXECUTABLE(te), 0, NULL, NULL);
	g_assert_cmpint(ret, ==, 0);
	g_assert_true(te->was_called);
	g_assert_cmpstr(bacon_executable_get_name(BACON_EXECUTABLE(te)), ==, "test-exec");

	g_object_unref(te);
}
```
