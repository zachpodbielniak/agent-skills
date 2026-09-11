#### Boxed Type Header

For lightweight value types without GObject overhead:

```c
#ifndef LC_MESSAGE_H
#define LC_MESSAGE_H

#if !defined(LC_INSIDE) && !defined(LC_COMPILATION)
#error "Only <libreclaw.h> can be included directly."
#endif

#include <glib-object.h>

G_BEGIN_DECLS

#define LC_TYPE_INBOUND_MESSAGE (lc_inbound_message_get_type())
/* Opaque value type; its storage is defined in the source file. */
typedef struct _LcInboundMessage LcInboundMessage;

GType lc_inbound_message_get_type(void) G_GNUC_CONST;

/**
 * lc_inbound_message_new:
 * @channel_id: channel identifier
 * @sender_id: (nullable): sender identifier
 * @body: message text
 *
 * Copies the supplied strings into a new record.
 *
 * Returns: (transfer full): the new message
 */
LcInboundMessage *
lc_inbound_message_new(const gchar *channel_id,
                       const gchar *sender_id,
                       const gchar *body);

/**
 * lc_inbound_message_copy:
 * @msg: a message
 *
 * Copies a message with an independent lifetime.
 *
 * Returns: (transfer full): the copied message
 */
LcInboundMessage *
lc_inbound_message_copy(const LcInboundMessage *msg);

/**
 * lc_inbound_message_free:
 * @msg: (nullable) (transfer full): message to release
 *
 * Releases the message and its owned strings.
 */
void
lc_inbound_message_free(LcInboundMessage *msg);

/**
 * lc_inbound_message_get_channel_id:
 * @msg: a message
 *
 * Returns a field owned by the message.
 *
 * Returns: (transfer none) (nullable): the stored field
 */
const gchar *
lc_inbound_message_get_channel_id(const LcInboundMessage *msg);

/**
 * lc_inbound_message_get_sender_id:
 * @msg: a message
 *
 * Returns a field owned by the message.
 *
 * Returns: (transfer none) (nullable): the stored field
 */
const gchar *
lc_inbound_message_get_sender_id(const LcInboundMessage *msg);

/**
 * lc_inbound_message_get_body:
 * @msg: a message
 *
 * Returns a field owned by the message.
 *
 * Returns: (transfer none) (nullable): the stored field
 */
const gchar *
lc_inbound_message_get_body(const LcInboundMessage *msg);

G_DEFINE_AUTOPTR_CLEANUP_FUNC(LcInboundMessage, lc_inbound_message_free)

G_END_DECLS

#endif /* LC_MESSAGE_H */
```
