# interfaces workflow

Read the shared [C conventions](../conventions.md) first. Follow the steps relevant to the task; optional variants are loaded only when selected.

- [1. Gather Requirements](guide-1-gather-requirements.md)
- [2. Derive Naming](guide-2-derive-naming.md)
- [3. Generate Interface Header](guide-3-generate-interface-header.md)
- [4. Generate Interface Source](guide-4-generate-interface-source.md)
- [5. Interface with Signals](guide-5-interface-with-signals.md)
- [6. Implementing the Interface in a Concrete Type](guide-6-implementing-the-interface-in-a-concrete-type.md)
- [7. Async Interface Pattern](guide-7-async-interface-pattern.md)


Generates complete GInterface boilerplate including the interface header (with vtable struct), default_init implementation, public wrapper functions, and example concrete implementation. All output follows gnu89 C conventions with `/* */` comments and TAB indentation.

## When to Use

- When creating a new GInterface for polymorphic dispatch
- When defining a contract that multiple GObject types should implement
- When the user says "create an interface", "add an interface", or "define a vtable"
- When designing plugin or module systems with swappable implementations


## Output Format

Two files per interface:

1. `{prefix}-{name}.h` — Interface declaration with vtable struct and public wrappers
2. `{prefix}-{name}.c` — Interface definition with `default_init` and wrapper implementations

Optionally, a third section showing how to implement the interface in a concrete type.

## Examples

**Input:** "Create a GInterface called DemoBellHandler in the DEMO namespace with a single `handle_bell` virtual method that takes no arguments and returns void"

**Output:** `demo-bell-handler.h` + `demo-bell-handler.c` with:
- `G_DECLARE_INTERFACE(DemoBellHandler, demo_bell_handler, DEMO, BELL_HANDLER, GObject)`
- Vtable with `void (*handle_bell)(DemoBellHandler *self)`
- `demo_bell_handler_handle_bell()` public wrapper
- `G_DEFINE_INTERFACE` + empty `default_init`

## Constraints

- Never generate code that uses `//` comments
- Never use C99 variable declarations mid-block
- Never omit `g_return_val_if_fail` / `g_return_if_fail` preconditions in wrappers
- Never skip the NULL check on vfunc pointers in wrappers
- Never put `G_DEFINE_INTERFACE` before `default_init` in the source file
- Always use `G_TYPE_FROM_INTERFACE(iface)` (not `G_TYPE_FROM_CLASS`) for interface signals
