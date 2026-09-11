#### Testing Boxed Types

```c
static void
test_message_copy(void)
{
	LcInboundMessage *orig;
	LcInboundMessage *copy;

	orig = lc_inbound_message_new("matrix", "@alice:ex.com",
	                               "Alice", "!room:ex.com",
	                               NULL, "hello", 1700000000);
	g_assert_nonnull(orig);

	copy = lc_inbound_message_copy(orig);
	g_assert_nonnull(copy);
	g_assert_true(orig != copy);

	g_assert_cmpstr(lc_inbound_message_get_body(copy), ==, "hello");
	g_assert_cmpstr(lc_inbound_message_get_sender_id(copy), ==, "@alice:ex.com");

	lc_inbound_message_free(orig);
	lc_inbound_message_free(copy);
}
```
