#### File I/O

| Python | C (GLib) |
|--------|----------|
| `open(p).read()` | `g_file_get_contents (p, &data, &len, &err)` |
| `open(p,'w').write(d)` | `g_file_set_contents (p, d, -1, &err)` |
| `Path(a) / b` | `g_build_filename (a, b, NULL)` |
| `p.parent` | `g_path_get_dirname (p)` |
| `p.name` | `g_path_get_basename (p)` |
| `p.exists()` | `g_file_test (p, G_FILE_TEST_EXISTS)` |
| `p.is_dir()` | `g_file_test (p, G_FILE_TEST_IS_DIR)` |
| `os.listdir()` | `GDir *d = g_dir_open(); while ((name = g_dir_read_name(d))) { ... }` |
| `os.makedirs()` | `g_mkdir_with_parents (path, 0755)` |
