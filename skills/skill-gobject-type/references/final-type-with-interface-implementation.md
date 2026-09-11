#### Final Type with Interface Implementation

When the type implements a GInterface, use `G_DEFINE_FINAL_TYPE_WITH_CODE`:

```c
static void bacon_echo_executable_iface_init(BaconExecutableInterface *iface);

G_DEFINE_FINAL_TYPE_WITH_CODE(BaconEchoCommand, bacon_echo_command,
    BACON_TYPE_COMMAND,
    G_IMPLEMENT_INTERFACE(BACON_TYPE_EXECUTABLE,
                          bacon_echo_executable_iface_init))
```
