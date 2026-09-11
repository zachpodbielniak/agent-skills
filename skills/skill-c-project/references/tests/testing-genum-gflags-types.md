#### Testing GEnum / GFlags Types

```c
static void
test_channel_state_type(void)
{
	GType type;
	GEnumClass *klass;
	GEnumValue *val;

	type = LC_TYPE_CHANNEL_STATE;
	g_assert_true(type != G_TYPE_INVALID);
	g_assert_true(G_TYPE_IS_ENUM(type));

	klass = g_type_class_ref(type);
	g_assert_nonnull(klass);

	val = g_enum_get_value(klass, LC_CHANNEL_STATE_CONNECTED);
	g_assert_nonnull(val);
	g_assert_cmpstr(val->value_nick, ==, "connected");

	g_type_class_unref(klass);
}
```
