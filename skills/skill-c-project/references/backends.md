# Backend boundaries, rendering, and input

Read for multiple windowing/rendering/toolkit implementations or a modular application that must embed. Different native stacks should implement one domain contract, not make every caller branch on a platform enum.

## Put native knowledge at the edge

Use abstract window/view/renderer objects where subclasses share lifecycle, and small plain-struct vtables for hot-path drawing operations without a type-system need. Backend-specific headers, handles, font caches, and event translation live under concrete backend directories. A factory/composition unit selects implementations; modules call abstract helpers.

An opaque native handle escape hatch may be necessary for embedding. Document backend kind, lifetime, and owning thread, and keep it optional. A `gpointer` does not make code portable if every consumer casts it to GTK or X11. Never let core or plugin code reach a concrete renderer's struct to draw an overlay.

Build-time availability and runtime selection differ. Some toolkits cannot coexist in one binary; others can be additive. Express compatibility in feature checks and link sets, report unsupported selection explicitly, and do not infer exclusivity from an outdated architecture diagram.

## Define the common behavior

Specify coordinate spaces (cells, logical pixels, physical pixels), scale, clipping, colors/alpha, glyph/image ownership, and missing-operation behavior. A render context is normally borrowed only for the current draw; a plugin cannot retain stack-backed context or native surfaces without an explicit contract. Optional operations need a fallback or a visible unsupported result, not a null vtable call.

Keep window/view membership and active selection in the shared model. When removing an active view, choose the replacement, update model and native presentation, then emit the documented notification. Observers reading the public getter from a callback must see the same state the signal describes. Retain objects across callbacks if handlers may remove them.

Use one invariant for graphics geometry across backends: after scale/font/size changes, recompute dependent cell metrics, grid dimensions, viewport, and caches consistently. Test high-DPI and resizing as state transitions rather than checking one screenshot.

## Normalize input once

Translate native events into a common event record that preserves translated symbol/text, base symbol where needed for shortcut matching, physical keycode, modifiers, and press/release. A shifted punctuation shortcut and text entry use different information; do not overwrite translated text with a shortcut fallback.

Centralize modifier normalization and configured binding parsing. Define treatment of lock modifiers, extra modifiers, repeat, and modal input. Run module interception and core bindings in a documented order with exactly-once fallback. Expose binding/help descriptions from the same active registry that dispatch uses; a second handwritten help table drifts.

Use dirty-region/line tracking where rendering cost warrants it. Invalidate caches on every input they depend on (scale, font, palette, backend/surface generation), and bound caches. Verify all consumers use common geometry and rendering contracts; adding a new operation requires checking every implementation and module using it.

## Example: portable overlay

A history overlay calls `DockRenderOps` rectangle/text operations and reads normalized cell geometry. It imports no native window headers. Fake ops record draw calls in a headless test; real backend tests check clipping and scale. If an optional image operation is unavailable, the overlay follows its documented text fallback while the rest of the application remains functional.

## Verification

Use minimal fake subclasses/ops to test active-view removal, model-before-notify ordering, no-backend defaults, optional vfunc absence, and consumed-input fallback. Add a backend parity matrix for operations actually supported: resize/scale, text, selection, clipboard, overlays, images, and cleanup. Run native smoke tests separately and report unsupported or unavailable cells instead of claiming every backend is covered by one mock test.
