# Modules, plugins, and deterministic hooks

Read for optional feature modules, native GModule loading, or replacing per-feature patches with extension contracts. Pair with [interfaces](interfaces/index.md), [configuration](configuration.md), and [backends](backends.md).

## Keep three mechanisms distinct

| Mechanism | Purpose | Identity |
|-----------|---------|----------|
| Feature module | Enable a coherent set of types/services/pages | Descriptor in a registry |
| Hook implementation | Extend a behavior at a typed interception point | GInterface on an object |
| Loadable plugin | Deliver implementation code at runtime | Shared object with a versioned entry contract |

A built-in feature need not be a `.so`, and a plugin may register several features. Compile-time availability, configured enabled state, and active lifecycle state are separate. Do not start disabled modules simply to discover their metadata.

## Feature registration and dependencies

Give each module stable identity, description, required/optional dependencies, capabilities, and a configuration entry. Resolve dependencies before opening storage or starting services. A small static dependency table may be ordered so requirements precede dependents; validate that rule. For arbitrary plugin graphs use cycle detection/topological ordering and report missing requirements/cycles by name.

Disable features at the registry/service boundary so REST, forms, CLI, reports, and tools agree. Hiding a menu is insufficient. Disabled features retain stored data; re-enabling should not silently recreate or erase it. Distinguish a missing build feature from a configured-off feature in diagnostics.

## Typed extension dispatch

Use a base module for common identity/configure/activate/deactivate lifecycle and GInterfaces for independent hook families: input interception, navigation transforms, status/menu contribution, render overlays, or domain events. Public wrappers define defaults for absent methods.

Define each hook's reduction explicitly:

- **Consumable:** ordered handlers run until one returns handled; fallback executes only if none consumes.
- **Broadcast:** all active handlers receive the event; specify ordering if meaningful.
- **Transform:** each handler sees the previous result; specify transfer/replacement ownership.
- **Collector:** combine contributions with defined ownership and deduplication/order.
- **Decision:** distinguish allow, deny, and no opinion; choose a policy appropriate to the operation, with required verification failing closed.

Select interfaces once when registering and maintain per-hook dispatch lists when events are frequent. Define ascending/descending priority, ties, and whether changing priority requires rebuilding lists. Compare priorities relationally; subtraction can overflow. Encode per-hook precedence in registration policy rather than scattering module-name exceptions through unrelated dispatchers.

Define reentrant mutation: either prohibit/defer registration/removal during dispatch or iterate a reference-held snapshot. A callback deactivating itself must not invalidate the next node or leave a stale borrowed pointer. Publish active state only after activation succeeds; unwind partial activation and deactivate in dependency-reverse order.

## Native loader and lifetime

Check support, open the module, resolve the documented entry symbol, and validate ABI/capabilities before invoking incompatible code. Verify the returned GType is a concrete subclass/implementation of the expected contract, reject duplicate identity, configure, then activate. Include plugin path and phase in errors. Native plugins are trusted executable code, not a sandbox.

Code registered as static GTypes can remain referenced by the process type system after instances die. A simple loader should keep such code resident, including failure paths after registration; closing a handle after “wrong type” or duplicate registration may still leave registered callbacks pointing into unloaded code. Making the module resident before calling an entrypoint that can register static types is a simple conservative policy. If genuine unloading is required, use a complete dynamic-type lifecycle (for example `GTypeModule`) and prove no instances, class data, sources, signals, or function pointers survive. [GModule residency](https://docs.gtk.org/gmodule/method.Module.make_resident.html) prevents unloading for the simple policy.

Logical deactivate/reload of configuration is distinct from unloading machine code. Disconnect hooks, timers, external resources, and signal handlers before releasing instance references. Keep owned module references separate from borrowed name indexes; clear borrowing structures before their owners.

## Adding a module end to end

Implement its descriptor/type and hook interfaces; register its build target and dependencies; add default configuration and help/list metadata; add a safe enabled integration fixture if the project has one; document behavior and lifecycle; build the actual `.so` before loader tests. Automatic directory discovery does not create schema/docs entries for you.

## Example and verification

A `history` module handles a configured shortcut and contributes an overlay through two interfaces. Input is consumable; overlay drawing is broadcast. Test disabled/no-module defaults, deterministic priorities and ties, unrelated modifiers falling through, self-deactivation, activation failure, duplicate names, missing/wrong entrypoints, and a real plugin load. Ensure plugin-dependent tests cannot silently skip because their build prerequisite was omitted.
