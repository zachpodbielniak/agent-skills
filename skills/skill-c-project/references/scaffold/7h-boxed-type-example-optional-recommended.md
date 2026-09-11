#### 7h. Boxed Type Example (optional, recommended)

When the project needs lightweight value types (messages, tokens, result structs),
create them in `src/boxed/`. Here is the pattern. Refer to [type patterns](../types/index.md)
for the full boxed type template.

```c
/* In the header (src/boxed/{project}-result.h): */

#define {PREFIX}_TYPE_RESULT ({prefix}_result_get_type())

typedef struct _{Prefix}Result {Prefix}Result;

struct _{Prefix}Result
{
    gboolean success;
    gchar   *message;
    gint     code;
};

GType          {prefix}_result_get_type (void) G_GNUC_CONST;
{Prefix}Result *{prefix}_result_new     (gboolean     success,
                                         const gchar *message,
                                         gint         code);
{Prefix}Result *{prefix}_result_copy    (const {Prefix}Result *src);
void            {prefix}_result_free    ({Prefix}Result *self);

G_DEFINE_AUTOPTR_CLEANUP_FUNC({Prefix}Result, {prefix}_result_free)

/* In the source (src/boxed/{project}-result.c): */

G_DEFINE_BOXED_TYPE({Prefix}Result, {prefix}_result,
                    {prefix}_result_copy, {prefix}_result_free)
```

Boxed types are ideal for data passed through signals, stored in collections,
or returned from functions where full GObject overhead is unnecessary. Use them
instead of raw structs to get: `g_autoptr()` cleanup, GObject Introspection
support, and GValue/signal compatibility.

---
