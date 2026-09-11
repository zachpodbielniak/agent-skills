### 4. Generate Interface Source

```c
#ifndef BACON_COMPILATION
#define BACON_COMPILATION
#endif
#include "bacon-executable.h"

/**
 * SECTION:bacon-executable
 * @title: BaconExecutable
 * @short_description: Interface for anything that can be executed
 *
 * #BaconExecutable is a GInterface that defines the fundamental
 * contract for anything the shell can run.
 */

G_DEFINE_INTERFACE(BaconExecutable, bacon_executable, G_TYPE_OBJECT)

static void
bacon_executable_default_init(BaconExecutableInterface *iface)
{
	/* No default implementations or signals */
	(void)iface;
}

gint
bacon_executable_execute(BaconExecutable  *self,
                         gint              argc,
                         gchar           **argv,
                         GError          **error)
{
	BaconExecutableInterface *iface;

	g_return_val_if_fail(BACON_IS_EXECUTABLE(self), -1);
	g_return_val_if_fail(argc >= 0, -1);
	g_return_val_if_fail(error == NULL || *error == NULL, -1);

	iface = BACON_EXECUTABLE_GET_IFACE(self);
	if (iface->execute == NULL) {
		g_set_error_literal(error, G_IO_ERROR, G_IO_ERROR_NOT_SUPPORTED,
		                    "This executable does not implement execute");
		return -1;
	}

	return iface->execute(self, argc, argv, error);
}

const gchar *
bacon_executable_get_name(BaconExecutable *self)
{
	BaconExecutableInterface *iface;

	g_return_val_if_fail(BACON_IS_EXECUTABLE(self), NULL);

	iface = BACON_EXECUTABLE_GET_IFACE(self);
	g_return_val_if_fail(iface->get_name != NULL, NULL);

	return iface->get_name(self);
}

const gchar *
bacon_executable_get_description(BaconExecutable *self)
{
	BaconExecutableInterface *iface;

	g_return_val_if_fail(BACON_IS_EXECUTABLE(self), NULL);

	iface = BACON_EXECUTABLE_GET_IFACE(self);
	g_return_val_if_fail(iface->get_description != NULL, NULL);

	return iface->get_description(self);
}
```

**Key patterns:**
- `G_DEFINE_INTERFACE(Type, type_func, PrerequisiteGType)` — 3rd arg is the prerequisite GType
- `default_init` is called `{type_func}_default_init` and receives the interface pointer
- Wrapper functions use `{NS}_IS_{NAME}(self)` for type checking
- Wrapper functions use `{NS}_{NAME}_GET_IFACE(self)` to get the vtable
- Always check that the vfunc pointer is non-NULL before calling
