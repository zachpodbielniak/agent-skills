# GTK clients and observable presentation

Read for GTK4/libadwaita applications, client windows, page organization, or asynchronous view updates. Keep GTK dependencies in the frontend or concrete backend, with [architecture](architecture.md) and [async contexts](async-contexts.md) defining the service boundary.

## Compose a thin frontend

Use an application object for activation and windows; a window/controller owns its connection or in-process service reference, presentation model, cancellables, and page state. Domain operations remain in the library/service. Widgets collect input and render results; a preference panel does not become another configuration parser or storage writer.

Split pages by cohesive feature, with one frontend-private header for shared instance state and helpers. Export only helpers genuinely used across page files; single-page functions remain `static`. Keep that header out of public headers, umbrella includes, GIR, and the core's include graph. A reusable chooser, navigation row, or follow-scroll helper belongs at the nearest shared frontend scope.

Use stable entity IDs and observable list models for collections. Separate row identity from position and from transient widget pointers. On refresh, preserve selection/focus and update the model before emitting notifications so observers see a coherent state. Do not rebuild the entire page for every unrelated event.

## Async views

GTK objects belong to the UI thread, and the UI thread never does I/O or heavy compute. Run loads, saves, queries, parses, and thumbnailing on workers that return plain/owned results, then apply on the UI context. See [main-loop offload](main-loop-offload.md). Do not access widgets from a worker merely because a pointer is reference-counted. See the [GTK threading contract](https://docs.gtk.org/gtk4/section-threading.html).

Each request captures the selected entity ID and view generation. Completion checks that both still match before applying. Retain only the state required to finish; use explicit disconnect/cancellation or a checked weak reference for a closing view. Never capture a raw widget pointer in a callback that outlives it.

Avoid synchronous wrappers that iterate the UI context while building a list: nested dispatch can enter the same refresh twice. Prefer an asynchronous refresh with in-progress/dirty state: an event during refresh marks another refresh needed, and completion schedules at most one follow-up. If maintaining an existing synchronous path, guard reentrancy and construct replacement state before swapping it.

## User-visible state

Distinguish connecting, connected, stale/resynchronizing, failed, and version/capability mismatch. Do not display a previous server's data as live after switching connections. Share event-gap handling with other clients through the reusable client API.

For streaming text, follow only while the user is at the live edge. Keep selection, expanded sections, drafts, and scroll state across unrelated refreshes. Use bounded updates and coalesced invalidations; heavy layout or text preparation runs on a worker; event handlers only apply prepared results.

Use native GTK controls, semantic actions, accessible labels, keyboard navigation, and meaningful empty/error/busy states. Apply common UI behavior through helpers instead of cloning whole dialogs. Share validation with the core while preserving field-specific error presentation.

## Example: refresh while selection changes

Selecting job A starts an async detail fetch. The user selects job B before A completes. A's result is discarded for presentation, B remains selected, and a reconnect refresh updates the underlying list without stealing focus. Closing the window cancels its requests and releases handlers; the daemon continues running.

## Verification

Test selection generation, duplicate refresh coalescing, model/notification ordering, and disconnect/reconnect state without a display where possible. Run separate GTK smoke tests for real widget lifecycle, page activation, keyboard actions, resize, and close during a pending request. A mock backend proves the controller contract, not toolkit rendering. Keep any missing display/backend skip visible in the report.
