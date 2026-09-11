### 5. Code Style Rules

These are **mandatory** for all generated code:

- **C standard:** gnu89 (`-std=gnu89`). Declare all variables at block top. No `for(int i=...)`.
- **Comments:** `/* */` only, never `//`.
- **Indentation:** TAB characters (4-space width).
- **Naming:** `lowercase_snake_case` for functions/variables, `PascalCase` for types, `UPPER_SNAKE_CASE` for macros/defines.
- **Return types on separate line** from function name in definitions.
- **Function parameters follow the user's multiline declaration/definition style; preserve surrounding style in narrow edits.
- **GTK-Doc annotations** on all public API: `(transfer none)`, `(transfer full)`, `(nullable)`, etc.
- **`g_return_val_if_fail` / `g_return_if_fail`** preconditions on all public methods.
- **`(void)param;`** to suppress unused parameter warnings.
- **`G_PARAM_STATIC_STRINGS`** on all property specs.
- **Private struct** declared in .c file only (never in header for final types).
- **Compilation guard:** define `{PREFIX}_COMPILATION` once in the build or protect a source-local definition with `#ifndef`.
- **Include guard:** `{PREFIX}_INSIDE` / `{PREFIX}_COMPILATION` check in header.
- **Zero warnings** under `-Wall -Wextra`.
