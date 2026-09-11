#### Boxed Type Source

```c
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
```
