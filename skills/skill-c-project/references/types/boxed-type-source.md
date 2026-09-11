#### Boxed Type Source

```c
#ifndef LC_COMPILATION
#define LC_COMPILATION
#endif
#include "lc-message.h"

struct _LcInboundMessage
{
	gchar  *channel_id;
	gchar  *sender_id;
	gchar  *body;
};

G_DEFINE_BOXED_TYPE(LcInboundMessage, lc_inbound_message,
                    lc_inbound_message_copy, lc_inbound_message_free)

LcInboundMessage *
lc_inbound_message_new(const gchar *channel_id,
                       const gchar *sender_id,
                       const gchar *body)
{
	LcInboundMessage *msg;

	g_return_val_if_fail(channel_id != NULL, NULL);
	g_return_val_if_fail(body != NULL, NULL);

	msg = g_new0(LcInboundMessage, 1);
	msg->channel_id = g_strdup(channel_id);
	msg->sender_id  = g_strdup(sender_id);
	msg->body       = g_strdup(body);

	return msg;
}

LcInboundMessage *
lc_inbound_message_copy(const LcInboundMessage *msg)
{
	g_return_val_if_fail(msg != NULL, NULL);
	return lc_inbound_message_new(msg->channel_id, msg->sender_id, msg->body);
}

void
lc_inbound_message_free(LcInboundMessage *msg)
{
	if (msg == NULL)
		return;
	g_free(msg->channel_id);
	g_free(msg->sender_id);
	g_free(msg->body);
	g_free(msg);
}

/* Borrowed accessors preserve the owning record's lifetime contract. */
const gchar *
lc_inbound_message_get_channel_id(const LcInboundMessage *msg)
{
	g_return_val_if_fail(msg != NULL, NULL);
	return msg->channel_id;
}

const gchar *
lc_inbound_message_get_sender_id(const LcInboundMessage *msg)
{
	g_return_val_if_fail(msg != NULL, NULL);
	return msg->sender_id;
}

const gchar *
lc_inbound_message_get_body(const LcInboundMessage *msg)
{
	g_return_val_if_fail(msg != NULL, NULL);
	return msg->body;
}
```
