### 9. Assertion Quick Reference

| Assertion | Use For |
|-----------|---------|
| `g_assert_true(expr)` | Boolean conditions |
| `g_assert_false(expr)` | Negative conditions |
| `g_assert_null(ptr)` | Pointer is NULL |
| `g_assert_nonnull(ptr)` | Pointer is non-NULL |
| `g_assert_cmpint(a, op, b)` | Integer comparison (==, !=, <, >, <=, >=) |
| `g_assert_cmpuint(a, op, b)` | Unsigned integer comparison |
| `g_assert_cmpstr(a, op, b)` | String comparison |
| `g_assert_cmpfloat(a, op, b)` | Float comparison |
| `g_assert_no_error(error)` | GError is NULL |
| `g_test_skip(reason)` | Skip test with message |
| `g_test_expect_message(domain, level, pattern)` | Expect log message |
| `g_test_assert_expected_messages()` | Verify expected messages |
