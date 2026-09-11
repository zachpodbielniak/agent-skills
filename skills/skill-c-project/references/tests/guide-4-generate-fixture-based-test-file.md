### 4. Generate Fixture-Based Test File

For tests that need shared setup/teardown (temporary files, database connections, complex state):

```c
#include <glib.h>
#include <glib-object.h>
#include <glib/gstdio.h>
#include <string.h>
#include <unistd.h>

#ifndef BACON_COMPILATION
#define BACON_COMPILATION
#endif
#include "../src/core/bacon-shell.h"
#include "../src/core/bacon-environment.h"

/* ================================================================
 * Fixture
 * ================================================================ */

static gchar *_original_dir = NULL;
static gchar *_tmpdir = NULL;

static void
setup_test_env(void)
{
	gchar *subdir;

	_original_dir = g_get_current_dir();
	_tmpdir = g_dir_make_tmp("bacon-test-XXXXXX", NULL);
	g_assert_nonnull(_tmpdir);

	/* Create directory structure for tests */
	subdir = g_build_filename(_tmpdir, "projects", NULL);
	g_mkdir_with_parents(subdir, 0755);
	g_free(subdir);
}

static void
teardown_test_env(void)
{
	gchar *cmd;

	if (_original_dir != NULL) {
		chdir(_original_dir);
		g_free(_original_dir);
		_original_dir = NULL;
	}
	if (_tmpdir != NULL) {
		cmd = g_strdup_printf("rm -rf '%s'", _tmpdir);
		system(cmd);
		g_free(cmd);
		g_free(_tmpdir);
		_tmpdir = NULL;
	}
}

/* ================================================================
 * Tests using fixture
 * ================================================================ */

static void
test_shell_working_directory(void)
{
	BaconShell *shell;

	setup_test_env();

	shell = bacon_shell_new(BACON_FLAG_NONE);
	g_assert_nonnull(shell);

	/* ... test with temporary directory ... */

	g_object_unref(shell);
	teardown_test_env();
}

int
main(int argc, char *argv[])
{
	g_test_init(&argc, &argv, NULL);

	g_test_add_func("/shell/working-directory", test_shell_working_directory);

	return g_test_run();
}
```
