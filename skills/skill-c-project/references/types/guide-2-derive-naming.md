### 2. Derive Naming

From the project prefix and type name, derive all identifiers:

```
Project prefix:  BACON
Type name:       BaconShell
lowercase:       bacon_shell
UPPERCASE:       BACON_SHELL
get_type:        bacon_shell_get_type
TYPE macro:      BACON_TYPE_SHELL
```

**Rules:**
- Prefix + Name must decompose cleanly: `BaconShell` -> `BACON` + `SHELL`
- Functions use `lowercase_snake_case` with project prefix: `bacon_shell_new()`
- Type macro: `{PREFIX}_TYPE_{NAME}` -> `BACON_TYPE_SHELL`
- File names: `{prefix}-{name}.h` and `{prefix}-{name}.c` (kebab-case)
