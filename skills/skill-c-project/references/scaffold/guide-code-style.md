### Code Style
- Never use `//` comments — always `/* */`
- Always use gnu89 (`-std=gnu89`), TAB indentation (4-space width)
- Default git branch is always `master`
- License is always AGPL-3.0-or-later unless the user explicitly specifies otherwise
- Always include the `{PREFIX}_INSIDE` / `{PREFIX}_COMPILATION` header guard pattern
- All public headers must use the `#if !defined(...INSIDE) && !defined(...COMPILATION)` guard
- Private headers (suffixed `-private.h`) are NOT installed
