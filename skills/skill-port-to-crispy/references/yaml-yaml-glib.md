#### YAML (yaml-glib)

```c
/* Python: yaml.safe_load(text) */
YamlParser *parser = yaml_parser_new ();
yaml_parser_load_from_data (parser, yaml_str, -1, &error);
YamlNode *root = yaml_parser_get_root (parser);
YamlMapping *mapping = yaml_node_get_mapping (root);
const gchar *val = yaml_mapping_get_string_member (mapping, "key");

/* Python: yaml.dump(data) -- manual string building */
GString *buf = g_string_new ("---\n");
g_string_append_printf (buf, "id: %s\n", id);
g_string_append_printf (buf, "status: %s\n", status);
g_string_append (buf, "---\n");
```
