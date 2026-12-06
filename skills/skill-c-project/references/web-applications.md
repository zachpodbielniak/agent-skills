# C web applications and server-rendered interfaces

Read for HTTP APIs, HTMX pages, dashboards, or a web frontend to a daemon. Pair with [data models](data-models.md) for metadata-driven CRUD and [daemon services](daemon-services.md) when the web process is a client.

## Choose which process owns behavior

| Shape | Web process responsibility | Write path |
|-------|----------------------------|------------|
| Web client of a daemon | HTTP session, pages, transport client, presentation cache | HTTP -> reusable IPC client -> daemon service |
| Integrated application server | HTTP adapter around owned services/repository | HTTP -> service/repository |

In both shapes, HTML pages, API responses, CLI requests, and MCP tools share the same domain operations. A web client must not open the daemon's store to bypass a missing operation. Add the operation to the service and protocol instead.

Use libsoup and the project's C HTTP/HTMX library where appropriate. Inspect current headers and working routes for request ownership, response construction, async handler support, and shutdown. Do not invent framework signatures. The generic route sequence below is an architectural procedure, not an assumed API.

## One route pipeline

1. Authenticate and resolve the request's actor/session at the route boundary.
2. Authorize the operation and entity scope, including feature/module availability.
3. Parse bounded inputs into typed values; distinguish absent, empty, invalid, and explicit null. Reject unsupported methods/content types and malformed IDs.
4. Invoke the shared query/service/write boundary with actor and expected version.
5. Translate domain errors into stable HTTP outcomes and field-level feedback. Never return a success fragment for a failed mutation.
6. Render a full document, partial HTML, or machine response from the same result/model.

Centralize guards and rendering helpers, but verify every registered route actually invokes them. A hidden navigation item is not access control. If a public health route exists, keep it to intentional build/readiness data; operational counts and records remain under their appropriate access checks.

## Metadata and page organization

For regular entities, derive routes, field validation, forms, lists, serialization, and machine tool schemas from one registry. Keep specialized pages for actual workflows: multi-step operations, reports, dashboards, or cross-entity actions. Reusing metadata should not force every interaction into generic CRUD.

Split shared page shell, navigation, rendering primitives, styles/resources, and feature pages into focused units. If generating HTML in C, put escaping behind shared helpers and treat trusted literals separately from user text. Validate URL schemes and encode attribute/URL contexts correctly; HTML text escaping alone is not enough for arbitrary script or CSS contexts. Keep large assets as managed resources when the project supports it.

Use server-rendered full pages for entry/navigation and HTMX fragments for targeted updates. Define stable swap targets, error targets, and post-write refresh behavior. Preserve active input and scroll state. A route handler runs on the server's loop thread, so it never does database queries, file reads, upstream HTTP, or heavy rendering itself: pause the message with `soup_server_message_pause()`, run the work on a worker, then set the response and `soup_server_message_unpause()` on the loop. See [main-loop offload](main-loop-offload.md). Avoid broad scans in every page render; use explicit actions or bounded caches with invalidation.

Use minimal client behavior where the browser needs it, with business rules on the server. Browser runtime glue does not justify duplicating validation or introducing another application stack.

## Browser requests and remote use

For cookie-authenticated writes apply the project's CSRF protections, secure session handling, and configured trusted-origin/proxy rules. An HTMX header is not authentication; CORS is not a substitute for authorization. Do not rely on an arbitrary Host header as trusted origin configuration. Verify unauthenticated and forbidden outcomes for both full pages and fragments.

Bound request bodies, uploads, pagination, and streamed queues. Resolve uploaded/static paths within the intended storage root. Log useful route/request/operation context after redaction. Transport exposure and TLS policy follow the deployment, not assumptions copied from a local-only web client.

## Example: one field, three surfaces

Add a multiline `notes` field to `DockAsset` metadata. Its declared kind/order reaches the field descriptor, so the generated form uses a multiline input, YAML/JSON round-trip it, and the CLI/tool schema offer the same field. The REST route and HTML form both call the shared save operation; stale versions both produce a conflict. A custom “schedule inspection” page calls a service operation instead of inventing a second asset serializer.

## Verification

Use an ephemeral local HTTP server and temporary storage. Test anonymous, authorized, and forbidden requests; invalid bodies; sensitive output; escaping hostile text; full versus fragment responses; stale writes; disabled modules; and pagination/filter collisions. For daemon-backed pages, use a fixture daemon/client and test disconnect/resync. Keep live browser/deployment checks distinct from hermetic route tests.
