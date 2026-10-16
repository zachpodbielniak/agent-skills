# Orchestrating clean-room agents

Read before delegating this workflow. A user may ask an agent to act as orchestrator and create workers for investigation, specification review, implementation, and release review. Follow that request using the host's supported tools; this reference does not itself launch agents, provision sandboxes, or confer legal authority. Reuse adequate evidence and approved packets rather than always starting another REA investigation.

## Roles and permissions

| Role | Permitted inputs and access | Deliverable |
|------|-----------------------------|-------------|
| Orchestrator | Scope, role/session identities, gate decisions, packet identities, status; treat itself as restricted if raw findings arrive | Assignments, routing, gate ledger, bounded status reports |
| Investigator | Authorized original artifacts, REA, restricted evidence store | Evidence and proposed functional specification in restricted storage |
| Specification reviewer | Proposed specification, necessary raw provenance, rights decisions | Approved frozen export or actionable rejection |
| Implementer | Approved export, allowed references, independent project code, approved build tools | Original implementation, tests, traceability and behavioral questions |
| Release reviewer | Candidate release, provenance records and restricted comparisons as necessary | Technical/process findings and unresolved legal/release decisions |

Use separate workers for investigation, specification review, and implementation. An authorized specification reviewer may also perform release review if its scope and exposure remain recorded. Never assign the implementer to inspect restricted originals for its own review. Agent review can check engineering evidence; it cannot impersonate counsel or fabricate a required human approval.

The orchestrator coordinates rather than writing implementation code or bypassing review. It may itself already be exposed; that is compatible with coordination only if it sends the implementer exclusively approved content. Do not insert its own remembered implementation advice into assignments. Keep raw artifacts in restricted storage and request status-only worker replies where possible. If tool results automatically return raw findings to the parent, record that exposure and keep the parent outside implementation.

## 1. Establish the execution boundary

Before launching an implementer, record what the runtime actually supports. Verify each control; do not infer isolation from agent names or separate working directories.

- **Context:** start a fresh session with no inherited conversation, investigator summaries, raw attachments, retrieved memories, or automatically injected restricted instructions. Inspect the launch inputs and the host's context-inheritance behavior. A reset prompt is insufficient.
- **Filesystem:** expose only the approved packet and independent working tree plus required build dependencies. Deny access to originals, evidence stores, sibling workspaces, shared Git object stores, home-directory caches, and restricted logs. Another worktree or `.gitignore` does not enforce this.
- **Tools and credentials:** remove REA evidence access, unrestricted host shell/filesystem escape paths, shared search indexes, restricted MCP endpoints, and credentials that could retrieve originals. Tool names alone do not prove their effective access scope.
- **Network and retrieval:** constrain retrieval to permitted references and dependencies where required by the boundary. Do not let broad search, agent memory, mounted sockets, or a remote tool become an alternate route to restricted inputs.
- **Messaging and artifacts:** prevent direct investigator-to-implementer messages, shared mailboxes, automatic transcript forwarding, and unrestricted CI artifact access. Only approved exports and reviewed amendments cross into implementation.

Record the configured permissions, observed verification results, launch/context identity, responsible operator, limitations, and date. Check denial with harmless sentinel files or dummy endpoints placed in restricted locations by the operator, never by trying to read original source into the implementer's context. Verify allowed packet access as well. Canary checks supplement configuration review; one denied path does not prove all escape routes are closed.

Fresh context controls only inherited information. If the host gives every worker the same unrestricted filesystem and tools, a fresh-context worker is still not access-isolated. Use a separately configured process, account, or sandbox with verified restrictions if available and authorized. Do not silently install software or change host security settings. If controls cannot be established, continue investigation and specification review as permitted, then report `implementation blocked: isolation unverified` with the exact missing controls and a concrete handoff packet.

## 2. Run stages in dependency order

1. **Intake:** classify the parent and worker exposure, identify scope and existing evidence, and resolve the rights questions needed for the next action using the main skill. Record reviewers and decision owners.
2. **Investigate only gaps:** launch the investigator with bounded target/action authorization and the installed REA skill when needed. Require it to write evidence privately and return only status, artifact identifiers, and unresolved questions to the orchestrator.
3. **Review the proposed export:** launch a separate specification reviewer. Apply [handoff and records](handoff-and-records.md), including fixture/metadata review, path safety, manifest digests and authenticated decisions. A worker's `done` status is not approval.
4. **Freeze and stage:** transfer only the approved allowlist into a new implementation environment, preserving its reviewed bytes. Keep the staged export immutable to investigators. Verify packet identity and paths before consumption; reject changed files, unexpected extras and escaping symlinks.
5. **Launch the implementer:** only after both handoff approval and isolation verification. Supply the approved packet, scoped task, permitted references, project conventions and tools. Do not pass the parent transcript or raw provenance links.
6. **Resolve gaps through review:** route behavioral questions back to investigation, then through specification review. Deliver only frozen amendments to the implementer and update packet identity and affected tests.
7. **Review the release:** send the candidate and traceability to the release reviewer. Filter implementation feedback through the same boundary if it depends on restricted comparisons. Keep technical completion, legal review and publication authorization as distinct decisions.

Parallelize independent investigation questions or independent implementations only after their prerequisites pass. Every implementation worker needs the same verified boundary; resource limits are not grounds to combine exposed and unexposed roles. Keep dependent stages sequential. If agent capacity is limited, finish workers and launch subsequent stages with fresh sessions instead of repurposing an exposed session.

## 3. Make assignments self-contained

Each assignment states role, exposure classification, scope, allowed inputs and tools, output destination, prohibited transfers, required gate decisions, and stopping conditions. Supply the main skill and relevant references from an approved instruction source without bringing the investigation repository along.

Example investigator assignment:

> Act only as investigator for ArchiveReader 2.4 within the recorded authorization. Use REA to resolve the listed behavioral questions. Keep originals, evidence and draft specifications in restricted storage. Return status and opaque artifact IDs only. Do not author replacement code or message implementation workers.

Example specification-review assignment:

> Review draft packet AR-3 against its restricted provenance and recorded rights scope. Reject copied expression or implementation prescriptions. Inspect every proposed export, including fixtures and metadata. Return an authenticated approval tied to the frozen packet digest or a rejection with required corrections. Do not claim legal approval beyond recorded decisions.

Example implementer assignment, issued only after verified gates:

> Act only as implementer from approved packet AR-3 in the isolated workspace. Verify its manifest and allowed inputs before reading them. Build the specified archive reader independently, map requirements to tests, and record design decisions. Submit unknown behavior as questions with synthetic inputs. Do not retrieve original artifacts or contact investigators directly. Stop affected work and report an incident if excluded material arrives.

These examples are assignment patterns, not evidence that any approval, isolation, or access authorization already exists. Populate actual packet identities and constraints from verified records.

## 4. Route messages without leaking evidence

Maintain a gate ledger in the appropriate controlled store: task/role/session, allowed inputs, exposure, packet and release digests, state, reviewer decision reference, isolation evidence, unresolved issues and next owner. Use explicit states such as `investigating`, `review pending`, `packet approved`, `isolation verified`, `implementing`, `release review pending`, and `blocked`. Track packet approval and isolation independently; both are prerequisites to implementation.

For each cross-boundary response, record the behavioral question ID, reviewer decision, approved amendment identity, recipient and receipt verification. The orchestrator forwards approved content unchanged; if it edits or adds substantive guidance, that content goes back for review. Never forward a transcript, raw stack trace, source excerpt, investigator patch, or unrestricted evidence URL as an answer.

Changes to the packet, context inputs, tool permissions, mounts, retrieval configuration or worker identity invalidate the affected prior verification. Recheck before resuming. Handle an unexpected raw message under the main skill's contamination procedure; cancellation or a fresh worker does not erase prior exposure or affected outputs. Preserve records and restrict affected work rather than rewriting the history.

## Example invocation and outcomes

> Orchestrate `skill-clean-room` using separate agents for investigation, specification review, implementation and release review. Reuse approved evidence. Verify fresh context and actual file/tool isolation before implementation; pass only reviewed packets and amendments. Report any boundary you cannot enforce and keep legal decisions attributable to their actual decision owners.

With verified isolation and an approved packet, launch implementation and continue through tests and release review. With fresh contexts but shared unrestricted host access, produce the reviewed handoff and identify the missing enforcement; do not start a claimed clean-room implementation. If a packet changes after approval, reject the changed transfer and request a new review instead of regenerating its hash to make it appear approved.
