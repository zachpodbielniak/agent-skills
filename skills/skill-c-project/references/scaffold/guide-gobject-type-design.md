### GObject type integration

Follow the [shared contract choices](../conventions.md) and [scaffold design decisions](guide-gobject-design-principles.md). The selected final, derivable, interface, or boxed type must match its header and source registration.

Properties and signals expose real state or behavior to callers; class-handler slots are appropriate for derivable types with that extension contract, not required on final objects. Register enum/flags types used in signals, properties, or GIR, and annotate the public API. Use the project's existing directory and symbol conventions for integration.
