### Step 10: Generate Test Scaffold

Create `tests/test-app.c` using patterns from [test patterns](../tests/index.md).

```c
/*
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

/* test-app.c - Tests for {Prefix}App */

#include <glib.h>
#include <glib-object.h>
#include "{project}.h"

static void
test_app_new(void)
{
    g_autoptr({Prefix}App) app = NULL;

    app = {prefix}_app_new();
    g_assert_nonnull(app);
    g_assert_true({PREFIX}_IS_APP(app));
}

static void
test_app_is_derivable(void)
{
    /* Verify the type is derivable (not final) */
    g_assert_true(G_TYPE_IS_DERIVABLE({PREFIX}_TYPE_APP));
}

/* ── Signal tests ─────────────────────────────────────────────────── */

static gboolean started_called = FALSE;

static void
on_started(
    {Prefix}App *app,
    gpointer    user_data
){
    (void)user_data;
    (void)app;
    started_called = TRUE;
}

static void
test_app_started_signal(void)
{
    g_autoptr({Prefix}App) app = NULL;

    app = {prefix}_app_new();
    started_called = FALSE;

    g_signal_connect(app, "started", G_CALLBACK(on_started), NULL);
    {prefix}_app_start(app);

    g_assert_true(started_called);
}

/* ── Property tests ───────────────────────────────────────────────── */

static void
test_app_running_property(void)
{
    g_autoptr({Prefix}App) app = NULL;
    gboolean running;

    app = {prefix}_app_new();

    g_object_get(app, "running", &running, NULL);
    g_assert_false(running);

    {prefix}_app_start(app);
    g_object_get(app, "running", &running, NULL);
    g_assert_true(running);

    {prefix}_app_stop(app);
    g_object_get(app, "running", &running, NULL);
    g_assert_false(running);
}

/* ── Version tests ────────────────────────────────────────────────── */

static void
test_version(void)
{
    guint major, minor, micro;
    const gchar *version_string;

    {prefix}_get_version(&major, &minor, &micro);
    g_assert_cmpuint(major, ==, {PREFIX}_VERSION_MAJOR);
    g_assert_cmpuint(minor, ==, {PREFIX}_VERSION_MINOR);
    g_assert_cmpuint(micro, ==, {PREFIX}_VERSION_MICRO);

    version_string = {prefix}_get_version_string();
    g_assert_nonnull(version_string);
}

int
main(
    int     argc,
    char  **argv
){
    g_test_init(&argc, &argv, NULL);

    g_test_add_func("/app/new", test_app_new);
    g_test_add_func("/app/is-derivable", test_app_is_derivable);
    g_test_add_func("/app/signal/started", test_app_started_signal);
    g_test_add_func("/app/property/running", test_app_running_property);
    g_test_add_func("/version/check", test_version);

    return g_test_run();
}
```

Refer to [test patterns](../tests/index.md) for additional test patterns (fixtures, signals,
properties, boxed types, error checking, etc.) as the project grows.

---
