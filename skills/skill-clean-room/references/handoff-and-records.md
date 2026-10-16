# Handoff and evidence records

Read when establishing the information boundary, exporting a specification, accepting a packet, or recovering from contamination. These fields are a record contract; adapt filenames to the project and keep records proportional to scope. Narrative records default to org-mode, manifests to YAML. Do not put restricted evidence in the implementation repository, even on another branch.

## Stores and authority

| Store | Contents | Access |
|-------|----------|--------|
| Restricted investigation | Originals, REA evidence, source agreements, raw traces, source mapping, exposure/incidents | Authorized investigator and reviewers |
| Approved export | Reviewed functional requirements, approved fixtures, reference allowlist, manifest, scoped decisions | Implementer receives frozen copies only |
| Implementation | Original source/tests, design rationale, traceability, dependencies, compatibility report | Implementer and appropriate reviewers |

Define who can write, approve, and read each store. Prefer separate repositories and access identities with only the approved export mounted into implementation. Separate directories alone are insufficient. Verify effective permissions, history access, tool endpoints, indexing, backups, agent memory, and automated attachments. Do not grant a globally connected REA evidence browser to an implementer.

## Required records

### Intake and exposure register — restricted

- Project and target name/version, artifact digest, intended interoperability function, in/out-of-scope features, intended distribution and jurisdictions.
- Acquisition source/date and applicable rights/terms references, allowed activities, open legal issues and decision owners.
- Each human/agent's role, session identity, declared prior exposure and known limits, access permissions, start/end times, handoffs.
- For AI use: model/session identifier when available, permitted tools/retrieval sources, context inputs, storage/retention arrangements, and limitations. Do not upload restricted material to an external provider without an appropriate authorization basis.

### Evidence register — restricted

- Stable evidence ID, original artifact digest/version, acquisition/analysis date, responsible investigator, tool/provider/version, bounded method.
- REA Evidence ID or independently stored record location; complete versus truncated coverage; observation versus inference; confidence and unresolved ambiguity.
- Input/output record identifiers, relevant environment/state, reproducibility procedure, rights restrictions and retention owner.
- Map every exported requirement to its supporting evidence; retain the mapping where reviewers can resolve it without granting implementer access to raw evidence.

### Functional specification — approved export

- Stable requirement ID and specification version; externally observable behavior and scope.
- Preconditions, input schema/ranges/encoding, outputs, state changes, failure categories, timing/order tolerances where relevant.
- Target versions and environment limits; observed/inferred/unknown status; confidence; acceptance test IDs.
- Opaque provenance reference resolvable by reviewers, disposition, reviewer, and necessary exact-interface-item rationale.
- Explicit unknowns and exclusions; no instructions derived from target control flow or internal architecture.

### Manifest and handoff decision — approved export

- Packet ID/version, approved purpose and recipients/roles, target identity, exported paths and SHA-256 digests, spec/test IDs, permitted public references and rights notes.
- Reviewer's identity and timestamp, exact packet identity reviewed, decision (`draft`, `approved`, `rejected`, or `superseded`), scope, exclusions, and pending issues.
- Keep the manifest digest in the separate decision record to avoid a self-referential hash. Authenticate the review decision through the project's actual review mechanism; a name typed by the author is not reviewer approval.
- Inventory the export recursively, including hidden files, archive members and metadata. Exclude symlinks or verify they cannot escape the packet; never import an unreviewed link target.
- Verify paths/digests on receipt before reading packet contents. A mismatch or added file requires re-review, not automatic import.

### Implementation traceability — implementation repository

- Requirement ID → spec version → implementation files/commits → test IDs and results.
- Independent design choices, alternatives and rationale; author/session; input packet identity.
- Third-party dependencies and reused material, exact versions, source, license, obligations, and scope; original work distinguished from permitted reuse.
- Unknowns, unsupported versions, deliberate compatibility deviations and their rationale.

### Release decision — reviewer-controlled

- Release commit and artifact digests, packaging/asset/dependency inventory, notices and license obligations.
- Compatibility coverage/results and limitations, provenance review, incidents/recovery decisions, legal review status and scoped conditions.
- Distinct technical reviewer, legal decision owner where required, and authorized release owner decisions; publication authorization is not implied by writing the packet.

## Behavioral question loop

1. Implementer submits a requirement ID, synthetic input, expected observable distinction, and reason the current specification is insufficient.
2. Investigator evaluates only within the authorized target/action scope and records raw results privately.
3. Reviewer converts adequate evidence into an approved requirement/test amendment, removing expressive or confidential content.
4. Implementer receives the frozen amendment, updates traceability, and runs affected tests. Questions with insufficient evidence stay unresolved.

Do not transfer raw evidence links as a shortcut. A pass/fail response may itself disclose sensitive facts; apply the same export scope to automated oracle responses. Rate limits, state changes, service costs, and external-system authorization still apply to reference testing.

## Incident record and resumption

Record incident ID/time, discovery method, exposed participants/sessions, restricted material identifiers, affected commits/files/tests/decisions, immediate containment, reviewer, affected dependency closure, and preservation location. Clean-side records reference the incident without embedding its contents.

The recovery decision specifies which work is retained and why, which work must be regenerated, the replacement implementer's exposure assessment, the approved packet, and new access controls. A fresh session is insufficient if the original inputs remain mounted or automatically retrieved. Preserve superseded records; never fabricate a retrospective exposure declaration.

## Concrete review exercise

An investigator exports two requirements: `FMT-001` specifies a public four-byte format identifier with an item-specific necessity record; `FMT-002` instructs the implementer to recreate a recovered private helper and its branch sequence. The reviewer can approve `FMT-001` within its documented rights scope but must reject `FMT-002`, requesting externally observable behavior instead. Synthetic truncation tests can cross after review; the original decompiler transcript cannot. If both are included in one manifest, that packet remains rejected until corrected and reviewed as a new version.
