#### Strings

| Python | C (GLib) |
|--------|----------|
| `f"text {var}"` | `g_strdup_printf ("text %s", var)` |
| `s.startswith("x")` | `g_str_has_prefix (s, "x")` |
| `s.endswith("x")` | `g_str_has_suffix (s, "x")` |
| `s.strip()` | `g_strstrip (g_strdup (s))` |
| `s.split(",")` | `g_strsplit (s, ",", -1)` → free with `g_strfreev()` |
| `",".join(lst)` | `g_strjoinv (",", strv)` |
| `s.lower()` | `g_ascii_strdown (s, -1)` |
| `s.upper()` | `g_ascii_strup (s, -1)` |
| `s.replace(a, b)` | `g_regex_replace_literal()` or manual |
| `"x" in s` | `strstr (s, "x") != NULL` |
| `s == other` | `g_strcmp0 (s, other) == 0` |
| `re.match(pat, s)` | `g_regex_new(); g_regex_match()` |
| string builder | `GString *buf = g_string_new (""); g_string_append_printf (buf, ...); g_string_free (buf, FALSE);` |
