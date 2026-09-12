#### Testing Expected Warnings

```c
static void
test_module_register_duplicate(void)
{
	DemoModuleManager *mgr;
	DemoModule *mod1;
	DemoModule *mod2;

	mgr = demo_module_manager_new();
	mod1 = g_object_new(TEST_TYPE_MODULE, NULL);
	mod2 = g_object_new(TEST_TYPE_MODULE, NULL);

	g_assert_true(demo_module_manager_register(mgr, mod1));

	g_test_expect_message(NULL, G_LOG_LEVEL_WARNING, "*already registered*");
	g_assert_false(demo_module_manager_register(mgr, mod2));
	g_test_assert_expected_messages();

	g_object_unref(mod1);
	g_object_unref(mod2);
	g_object_unref(mgr);
}
```
