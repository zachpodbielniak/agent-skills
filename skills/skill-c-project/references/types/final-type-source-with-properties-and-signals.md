#### Final Type Source (with properties and signals)

```c
#ifndef BACON_COMPILATION
#define BACON_COMPILATION
#endif
#include "bacon-shell.h"

/**
 * SECTION:bacon-shell
 * @title: BaconShell
 * @short_description: Top-level shell object
 *
 * #BaconShell is the central object...
 */

typedef struct _BaconShellPrivate BaconShellPrivate;

struct _BaconShellPrivate
{
	gchar    *name;
	gint      count;
	gboolean  active;
};

struct _BaconShell
{
	GObject parent_instance;
};

enum
{
	PROP_0,
	PROP_NAME,
	PROP_COUNT,
	N_PROPERTIES
};

static GParamSpec *properties[N_PROPERTIES];

enum
{
	SIGNAL_ACTIVATED,
	N_SIGNALS
};

static guint signals[N_SIGNALS];

G_DEFINE_FINAL_TYPE_WITH_PRIVATE(BaconShell, bacon_shell, G_TYPE_OBJECT)

static void
bacon_shell_get_property(GObject    *object,
                         guint       prop_id,
                         GValue     *value,
                         GParamSpec *pspec)
{
	BaconShellPrivate *priv;

	priv = bacon_shell_get_instance_private(BACON_SHELL(object));

	switch (prop_id) {
	case PROP_NAME:
		g_value_set_string(value, priv->name);
		break;
	case PROP_COUNT:
		g_value_set_int(value, priv->count);
		break;
	default:
		G_OBJECT_WARN_INVALID_PROPERTY_ID(object, prop_id, pspec);
		break;
	}
}

static void
bacon_shell_set_property(GObject      *object,
                         guint         prop_id,
                         const GValue *value,
                         GParamSpec   *pspec)
{
	BaconShellPrivate *priv;

	priv = bacon_shell_get_instance_private(BACON_SHELL(object));

	switch (prop_id) {
	case PROP_NAME:
		g_free(priv->name);
		priv->name = g_value_dup_string(value);
		break;
	case PROP_COUNT:
		priv->count = g_value_get_int(value);
		break;
	default:
		G_OBJECT_WARN_INVALID_PROPERTY_ID(object, prop_id, pspec);
		break;
	}
}

static void
bacon_shell_finalize(GObject *object)
{
	BaconShellPrivate *priv;

	priv = bacon_shell_get_instance_private(BACON_SHELL(object));

	g_free(priv->name);

	G_OBJECT_CLASS(bacon_shell_parent_class)->finalize(object);
}

static void
bacon_shell_class_init(BaconShellClass *klass)
{
	GObjectClass *object_class;

	object_class = G_OBJECT_CLASS(klass);
	object_class->get_property = bacon_shell_get_property;
	object_class->set_property = bacon_shell_set_property;
	object_class->finalize = bacon_shell_finalize;

	/**
	 * BaconShell:name:
	 *
	 * The display name of the shell.
	 */
	properties[PROP_NAME] =
		g_param_spec_string("name",
		                     "Name",
		                     "The display name",
		                     NULL,
		                     G_PARAM_READWRITE | G_PARAM_STATIC_STRINGS);

	/**
	 * BaconShell:count:
	 *
	 * An example integer property.
	 */
	properties[PROP_COUNT] =
		g_param_spec_int("count",
		                  "Count",
		                  "An example count",
		                  G_MININT, G_MAXINT, 0,
		                  G_PARAM_READWRITE | G_PARAM_STATIC_STRINGS);

	g_object_class_install_properties(object_class, N_PROPERTIES, properties);

	/**
	 * BaconShell::activated:
	 * @self: the shell
	 *
	 * Emitted when the shell is activated.
	 */
	signals[SIGNAL_ACTIVATED] =
		g_signal_new("activated",
		              G_TYPE_FROM_CLASS(klass),
		              G_SIGNAL_RUN_LAST,
		              0, NULL, NULL, NULL,
		              G_TYPE_NONE, 0);
}

static void
bacon_shell_init(BaconShell *self)
{
	BaconShellPrivate *priv;

	priv = bacon_shell_get_instance_private(self);
	priv->name = NULL;
	priv->count = 0;
	priv->active = FALSE;
}

BaconShell *
bacon_shell_new(void)
{
	return g_object_new(BACON_TYPE_SHELL, NULL);
}
```
