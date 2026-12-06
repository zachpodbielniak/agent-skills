#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Compile actual reference examples and exercise their observable contracts.
set -euo pipefail
repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
case "${1:-}" in
	-h|--help)
		printf 'Usage: bash tests/c-project.sh [--help|--license]\nExamples:\n  make tests-c-project\n  bash tests/c-project.sh\nRequires Fedora packages: gcc, glib2-devel, pkgconf-pkg-config, gawk.\n'
		exit 0 ;;
	--license) cat "${repo_dir}/LICENSE"; exit 0 ;;
	'') ;;
	*) printf 'Unknown argument: %s\n' "$1" >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || exit 1
scratch="$(mktemp -d)"
trap 'rm -rf -- "${scratch}"' EXIT
reference="${repo_dir}/skills/skill-c-project/references"
extract () {
	# Select a specific complete C fence, never invent missing template content.
	local file="$1" block="$2"
	awk -v block="$block" '/^```c$/ { count++; active = count == block; next } /^```$/ { active = 0 } active { print } END { if (count < block) exit 1 }' "$file"
}
extract "$reference/types/final-type-header.md" 1 > "$scratch/bacon-shell.h"
extract "$reference/types/derivable-type-header.md" 1 > "$scratch/bacon-command.h"
extract "$reference/types/boxed-type-header.md" 1 > "$scratch/lc-message.h"
extract "$reference/types/final-type-source-with-properties-and-signals.md" 1 > "$scratch/bacon-shell.c"
extract "$reference/types/derivable-type-source.md" 1 > "$scratch/bacon-command.c"
extract "$reference/types/boxed-type-source.md" 1 > "$scratch/lc-message.c"
extract "$reference/interfaces/guide-3-generate-interface-header.md" 1 > "$scratch/bacon-executable.h"
extract "$reference/interfaces/guide-4-generate-interface-source.md" 1 > "$scratch/bacon-executable.c"
cat > "$scratch/test-contracts.c" <<'C'
/* SPDX-License-Identifier: AGPL-3.0-or-later */
#include "bacon-shell.h"
#include "bacon-command.h"
#include "bacon-executable.h"
#include "lc-message.h"

/* A concrete subclass implements the interface without filling required vfuncs. */
typedef struct { BaconCommand parent; } TestCommand;
typedef struct { BaconCommandClass parent; } TestCommandClass;
static void test_command_iface_init(BaconExecutableInterface *iface);
G_DEFINE_TYPE_WITH_CODE(TestCommand, test_command, BACON_TYPE_COMMAND,
	G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE, test_command_iface_init))
static void
test_command_iface_init(BaconExecutableInterface *iface)
{
	/* Missing execute exercises the wrapper's recoverable failure path. */
	(void)iface;
}
static void
test_command_init(TestCommand *self)
{
	/* This test subclass has no additional instance state. */
	(void)self;
}
static void
test_command_class_init(TestCommandClass *klass)
{
	/* Inherit the base vfunc defaults for the dispatch assertions. */
	(void)klass;
}
static void
on_activated(BaconShell *self, guint *count)
{
	/* Count real signal delivery rather than querying signal registration alone. */
	(void)self;
	(*count)++;
}
static void
test_object(void)
{
	g_autoptr(BaconShell) shell = NULL;
	g_autofree gchar *name = NULL;
	gint count;
	guint activations;
	gpointer weak;

	/* Property roundtrip and signal callback must work on the generated object. */
	shell = bacon_shell_new();
	activations = 0;
	g_object_set(shell, "name", "demo", "count", 7, NULL);
	g_object_get(shell, "name", &name, "count", &count, NULL);
	g_assert_cmpstr(name, ==, "demo");
	g_assert_cmpint(count, ==, 7);
	g_signal_connect(shell, "activated", G_CALLBACK(on_activated), &activations);
	g_signal_emit_by_name(shell, "activated");
	g_assert_cmpuint(activations, ==, 1);
	weak = shell;
	g_object_add_weak_pointer(G_OBJECT(shell), &weak);
	g_clear_object(&shell);
	g_assert_null(weak);
}
static void
test_boxed(void)
{
	g_autoptr(LcInboundMessage) original = NULL;
	g_autoptr(LcInboundMessage) copy = NULL;

	/* A boxed copy must remain usable after its original owner is released. */
	original = lc_inbound_message_new("local", "sender", "hello");
	copy = g_boxed_copy(LC_TYPE_INBOUND_MESSAGE, original);
	g_assert_true(copy != original);
	g_clear_pointer(&original, lc_inbound_message_free);
	g_assert_cmpstr(lc_inbound_message_get_channel_id(copy), ==, "local");
	g_assert_cmpstr(lc_inbound_message_get_sender_id(copy), ==, "sender");
	g_assert_cmpstr(lc_inbound_message_get_body(copy), ==, "hello");
}
static void
test_dispatch(void)
{
	g_autoptr(BaconCommand) command = NULL;
	g_autoptr(GError) error = NULL;

	/* The derived object reaches both inherited defaults and interface wrappers. */
	command = g_object_new(test_command_get_type(), NULL);
	g_assert_cmpstr(bacon_command_get_name(command), ==, "TestCommand");
	g_assert_cmpint(bacon_command_run(command, 0, NULL, NULL), ==, 1);
	g_assert_cmpint(bacon_executable_execute(BACON_EXECUTABLE(command),
		0, NULL, &error), ==, -1);
	g_assert_error(error, G_IO_ERROR, G_IO_ERROR_NOT_SUPPORTED);
}
int
main(int argc, char **argv)
{
	/* Register behavior checks for each generated contract family. */
	g_test_init(&argc, &argv, NULL);
	g_test_add_func("/c-project/object", test_object);
	g_test_add_func("/c-project/boxed", test_boxed);
	g_test_add_func("/c-project/dispatch", test_dispatch);
	return g_test_run();
}
C
# pkg-config emits compiler words, not a shell program; never eval its output.
read -r -a compile_flags <<< "$(pkg-config --cflags glib-2.0 gobject-2.0 gio-2.0)"
read -r -a link_flags <<< "$(pkg-config --libs glib-2.0 gobject-2.0 gio-2.0)"
gcc -std=gnu89 -Wall -Wextra -Werror -Wformat=2 -Wshadow \
	-DBACON_COMPILATION -DLC_COMPILATION "${compile_flags[@]}" \
	"$scratch"/*.c "${link_flags[@]}" -o "$scratch/test-contracts"
"$scratch/test-contracts"

# The main-loop offload example must keep the loop responsive while its I/O stalls.
mkdir "$scratch/offload"
extract "$reference/main-loop-offload.md" 1 > "$scratch/offload/dock-read-file.c"
cat > "$scratch/offload/test-offload.c" <<'C'
/* SPDX-License-Identifier: AGPL-3.0-or-later */
#include <gio/gio.h>
#include <glib/gstdio.h>
#include <fcntl.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

void dock_read_file_async(const gchar *path, GCancellable *cancellable,
	GAsyncReadyCallback callback, gpointer user_data);
gchar *dock_read_file_finish(GAsyncResult *result, GError **error);

#define HEARTBEATS_BEFORE_RELEASE (10)

typedef struct {
	GMainLoop *loop;
	GThread *loop_thread;
	GThread *writer;
	GMutex lock;
	GCond cond;
	gboolean release;
	gchar *fifo;
	guint ticks;
	guint ticks_at_completion;
	gboolean completed;
	gboolean timed_out;
	gchar *contents;
} OffloadFixture;

static gpointer
release_fifo(gpointer data)
{
	OffloadFixture *fixture;
	gint64 end;
	gint fd;

	/*
	 * Wait for the heartbeat to ask for release. The 2 s fallback keeps a
	 * regression (I/O on the loop thread, so no heartbeat) a failure, not a hang.
	 */
	fixture = (OffloadFixture *)data;
	end = g_get_monotonic_time() + 2 * G_TIME_SPAN_SECOND;
	g_mutex_lock(&fixture->lock);
	while (!fixture->release)
		if (!g_cond_wait_until(&fixture->cond, &fixture->lock, end))
			break;
	g_mutex_unlock(&fixture->lock);
	fd = open(fixture->fifo, O_WRONLY);
	g_assert_cmpint(fd, >=, 0);
	g_assert_cmpint(write(fd, "ready", 5), ==, 5);
	close(fd);
	return NULL;
}

static gboolean
on_heartbeat(gpointer data)
{
	OffloadFixture *fixture;

	/* Ticks prove the loop dispatches while the worker blocks on the FIFO. */
	fixture = (OffloadFixture *)data;
	fixture->ticks++;
	if (fixture->ticks == HEARTBEATS_BEFORE_RELEASE) {
		g_mutex_lock(&fixture->lock);
		fixture->release = TRUE;
		g_cond_signal(&fixture->cond);
		g_mutex_unlock(&fixture->lock);
	}
	return fixture->completed ? G_SOURCE_REMOVE : G_SOURCE_CONTINUE;
}

static gboolean
on_deadline(gpointer data)
{
	OffloadFixture *fixture;

	/* Bound the test instead of hanging on a regression. */
	fixture = (OffloadFixture *)data;
	fixture->timed_out = TRUE;
	g_main_loop_quit(fixture->loop);
	return G_SOURCE_REMOVE;
}

static void
on_read(GObject *source, GAsyncResult *result, gpointer data)
{
	OffloadFixture *fixture;
	g_autoptr(GError) error = NULL;

	/* Completion must arrive on the loop thread with the worker's result. */
	(void)source;
	fixture = (OffloadFixture *)data;
	g_assert_true(g_thread_self() == fixture->loop_thread);
	fixture->contents = dock_read_file_finish(result, &error);
	g_assert_no_error(error);
	fixture->completed = TRUE;
	fixture->ticks_at_completion = fixture->ticks;
	g_main_loop_quit(fixture->loop);
}

static void
attach(GMainContext *context, GSource *source, GSourceFunc func, gpointer data)
{
	/* Private-context sources are attached explicitly, never via g_timeout_add. */
	g_source_set_callback(source, func, data, NULL);
	g_source_attach(source, context);
}

static void
test_loop_stays_responsive(void)
{
	OffloadFixture fixture;
	g_autoptr(GMainContext) context = NULL;
	g_autoptr(GSource) heartbeat = NULL;
	g_autoptr(GSource) deadline = NULL;
	g_autofree gchar *dir = NULL;

	memset(&fixture, 0, sizeof(fixture));
	dir = g_dir_make_tmp("offload-XXXXXX", NULL);
	g_assert_nonnull(dir);
	fixture.fifo = g_build_filename(dir, "stall", NULL);
	g_assert_cmpint(mkfifo(fixture.fifo, 0600), ==, 0);
	fixture.loop_thread = g_thread_self();

	/* GTask captures the thread-default context, so completion lands here. */
	context = g_main_context_new();
	g_main_context_push_thread_default(context);
	fixture.loop = g_main_loop_new(context, FALSE);
	heartbeat = g_timeout_source_new(5);
	deadline = g_timeout_source_new_seconds(10);
	attach(context, heartbeat, on_heartbeat, &fixture);
	attach(context, deadline, on_deadline, &fixture);

	g_mutex_init(&fixture.lock);
	g_cond_init(&fixture.cond);
	fixture.writer = g_thread_new("fifo-writer", release_fifo, &fixture);
	dock_read_file_async(fixture.fifo, NULL, on_read, &fixture);
	g_main_loop_run(fixture.loop);

	g_source_destroy(heartbeat);
	g_source_destroy(deadline);
	g_main_context_pop_thread_default(context);
	g_thread_join(fixture.writer);
	g_mutex_clear(&fixture.lock);
	g_cond_clear(&fixture.cond);

	g_assert_false(fixture.timed_out);
	g_assert_true(fixture.completed);
	g_assert_cmpuint(fixture.ticks_at_completion, >=, HEARTBEATS_BEFORE_RELEASE);
	g_assert_cmpstr(fixture.contents, ==, "ready");

	g_unlink(fixture.fifo);
	g_rmdir(dir);
	g_free(fixture.fifo);
	g_free(fixture.contents);
	g_main_loop_unref(fixture.loop);
}

int
main(int argc, char **argv)
{
	/* One responsiveness contract: blocked I/O never stalls the loop thread. */
	g_test_init(&argc, &argv, NULL);
	g_test_add_func("/c-project/main-loop-offload", test_loop_stays_responsive);
	return g_test_run();
}
C
gcc -std=gnu89 -Wall -Wextra -Werror -Wformat=2 -Wshadow \
	"${compile_flags[@]}" \
	"$scratch"/offload/*.c "${link_flags[@]}" -o "$scratch/test-offload"
"$scratch/test-offload"
printf 'C project reference contracts passed.\n'
