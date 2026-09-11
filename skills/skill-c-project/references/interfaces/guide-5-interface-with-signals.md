### 5. Interface with Signals

When an interface defines signals, add them in `default_init`:

```c
enum {
	SIGNAL_MESSAGE_RECEIVED,
	SIGNAL_CONNECTION_CHANGED,
	N_SIGNALS
};

static guint channel_signals[N_SIGNALS] = { 0 };

static void
lc_channel_default_init(LcChannelInterface *iface)
{
	/**
	 * LcChannel::message-received:
	 * @self: the channel that received the message
	 * @msg: (type LcInboundMessage): the inbound message
	 *
	 * Emitted when a new message arrives on this channel.
	 */
	channel_signals[SIGNAL_MESSAGE_RECEIVED] =
		g_signal_new("message-received",
		              G_TYPE_FROM_INTERFACE(iface),
		              G_SIGNAL_RUN_LAST,
		              0,    /* class_offset */
		              NULL, /* accumulator */
		              NULL, /* accumulator data */
		              NULL, /* C marshaller (use generic) */
		              G_TYPE_NONE,
		              1,
		              LC_TYPE_INBOUND_MESSAGE);
}

G_DEFINE_INTERFACE(LcChannel, lc_channel, G_TYPE_OBJECT)
```

**Note:** When adding signals, `G_DEFINE_INTERFACE` must come AFTER the `default_init` function. GLib calls `default_init` as part of the interface's type class initialization.
