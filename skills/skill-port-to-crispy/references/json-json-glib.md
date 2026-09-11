#### JSON (json-glib)

```c
/* Python: json.dumps(data) -> C: JsonBuilder */
JsonBuilder *b = json_builder_new ();
json_builder_begin_object (b);
json_builder_set_member_name (b, "id");
json_builder_add_string_value (b, item->id);
json_builder_set_member_name (b, "count");
json_builder_add_int_value (b, 42);
json_builder_end_object (b);

JsonGenerator *gen = json_generator_new ();
json_generator_set_root (gen, json_builder_get_root (b));
json_generator_set_pretty (gen, TRUE);
g_autofree gchar *json_str = json_generator_to_data (gen, NULL);
g_object_unref (gen);
g_object_unref (b);

/* Python: json.loads(text) -> C: JsonParser */
JsonParser *parser = json_parser_new ();
json_parser_load_from_data (parser, text, -1, &error);
JsonObject *obj = json_node_get_object (json_parser_get_root (parser));
const gchar *id = json_object_get_string_member (obj, "id");
gint64 count = json_object_get_int_member (obj, "count");
g_object_unref (parser);
```
