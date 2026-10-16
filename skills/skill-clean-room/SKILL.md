---
name: skill-clean-room
description: Build independent implementations from reviewed behavioral specifications after reverse engineering, with evidence separation, provenance, contamination handling, and legal review gates.
---

# Skill: Clean Room

## Description

Turn authorized reverse-engineering findings into a reviewable behavioral specification, then build an independently authored implementation from that specification. Complements the installed `reverse-engineer-anything` skill (REA): REA investigates; this skill controls what crosses into implementation. Produces evidence of the process, not a guarantee of legality, noninfringement, or litigation success. The separation rules below are conservative project controls, not universal legal requirements.

## When to Use

- Build a compatible replacement, protocol client, file-format reader, emulator, or migration tool from reverse-engineered behavior.
- Prepare a clean-room handoff from REA findings to a separate implementation team or agent session.
- Audit an existing reconstruction's provenance or recover from exposure to restricted material.
- Do not impose this process on an ordinary authorized source port; identify licensed reuse as such rather than claiming clean-room authorship.

## Prerequisites

- A defined target/version, intended compatibility scope, source-access basis, and destination project. Missing details permit planning, not assumed authorization.
- File/version-control tools and the destination project's build/test tools. No REA installation is needed to implement an already approved specification.
- The installed `reverse-engineer-anything` skill is an optional investigator-side dependency. Discover its actual location through the environment's skill catalog; do not hardcode a user's home or install tools silently.

## Instructions

### Orchestrated execution

The user can ask an agent to orchestrate this workflow and delegate its stages to separate subagents. When doing so, read [orchestration](references/orchestration.md) before launching workers. This skill supplies the procedure, not an executable orchestrator or sandbox: use the host's available delegation and isolation mechanisms, verify their effective boundaries, and report unsupported controls. Separate subagents do not by themselves establish clean-room separation.

### 1. Classify the session before opening target material

1. Identify the current role: orchestrator, investigator, specification reviewer, implementer, or release reviewer. Record target/version, requested outcome, participants, prior exposure, and known materials already in context. Do not inspect decompiled files merely to decide whether they are appropriate for an implementer.
2. If the session has seen original source, decompilation, disassembly, internal architecture, or other excluded material, keep it on the investigation/review side. It must not author the claimed clean implementation. A request to forget, a summary, renamed variables, a new branch, and context compaction do not undo exposure.
3. If only an approved specification is available, proceed as implementer without loading raw REA evidence. If a handoff or approval is missing, prepare the missing review work in the appropriate role; do not self-approve and implement in the same exposed context.
4. If the user chooses direct translation or licensed reuse instead, state the changed method honestly. Do not attach a clean-room claim to it.

### 2. Establish scope and rights before dependent work

Read [legal review](references/legal-review.md) when performing intake or release review. Reuse documented authorization within its actual scope; ask only for unresolved facts that affect the next action.

Record the artifact's origin and lawful access basis; owner/licensor; relevant agreements, employment/NDA obligations and licenses; places of analysis and intended distribution; commercial or internal use; interoperability objective; and whether access controls or third-party systems are involved. Separate permission to obtain, execute, analyze, copy, disclose, and distribute. User possession alone does not establish all of them.

Prefer published interface specifications and authorized observable behavior where sufficient. Record why additional analysis is needed. Classify each proposed action as allowed by the documented project basis, pending review, or excluded, with rationale and a named decision owner. The agent must not resolve disputed legal questions by assertion. Unknown jurisdiction or terms can leave legal review pending while independent planning continues.

### 3. Set up an actual information boundary

Read [handoff and records](references/handoff-and-records.md) before creating the boundary or accepting a packet.

- Investigator: may examine authorized originals using REA; stores raw evidence separately with restricted access.
- Specification reviewer: examines proposed exports and raw provenance where needed; approves only necessary functional information for the specified purpose. Remains outside implementation if exposed to restricted materials.
- Implementer: receives only the approved export, allowed public references, and independently authored project code. Designs architecture and algorithms independently.
- Release reviewer: assesses provenance and release contents; records technical and legal decisions separately. Legal decisions belong to a qualified reviewer for the applicable jurisdiction.

Use separate access-controlled stores and an allowlisted export. A Git worktree, branch, `.gitignore`, or instruction not to look is not an access-control boundary: Git objects, shared tools, indexes, and sibling paths may remain readable. If the environment cannot isolate access, report that limitation and stop at specification preparation rather than claiming verified separation.

An implementer agent needs a fresh context without inherited investigation messages, memory retrieval, attachments, or raw tool access. Forking full conversation history defeats the boundary. Check shared filesystem mounts, MCP evidence stores, search indexes, logs, caches, CI artifacts, and persistent memory. Record actual controls and known limits; do not claim a model's training history is known or clean. Do not place target-specific restricted findings into globally retrievable agent memory.

### 4. Investigate and write a functional specification

Only the investigator loads and follows the installed REA skill for new artifact analysis. Its general instruction to continue into reconstruction does not establish clean-room separation; use the reviewed handoff instead. Do not repeat an investigation if adequate, attributable evidence already exists.

Keep original artifact digests, REA Evidence IDs, tool/provider versions, analysis scope, and observations/inferences/unknowns in the restricted evidence register. REA retention, paging, and completeness limits remain relevant: static inference is not observed runtime behavior, and an incomplete tool preview is not a complete evidence record.

Write requirements in independent language describing inputs, outputs, externally visible state transitions, errors, bounds, encodings, ordering, and timing tolerances. Every requirement needs a stable ID, target version, evidence classification, confidence, and a reviewer-resolvable provenance reference. Mark unresolved behavior explicitly; do not fill gaps with reconstructed internals.

Exclude source, pseudocode, assembly, recovered control flow, internal names, copied architecture, expressive text, assets, secret keys, customer records, and undocumented implementation choices from the export. A paraphrase of decompiled steps is still unsuitable. Public availability alone does not make material suitable for reuse.

For exact interface names, numeric constants, wire bytes, error strings, or layouts claimed necessary for compatibility, record item-specific necessity, source, alternatives, and review disposition. Transfer only the minimum approved information. Separate functional requirements from visual branding, artwork, documentation, and optional stylistic similarity; independently author those components.

### 5. Review and freeze the handoff

The specification reviewer inspects every exported file, including tests, fixtures, filenames, metadata, archives, and embedded content. Reject copied expression and internal implementation prescriptions. Tests can leak original code or protected output just as a specification can.

Prefer independently generated synthetic fixtures. Record rights and redistribution limits for any reference outputs; do not assume outputs are unprotected. Keep sensitive raw comparisons on the investigator side and return approved behavioral assertions only.

Freeze the accepted export with file digests, spec version, requirement IDs, reviewer identity, decision date, allowed use, and unresolved/excluded items. A checksum binds a reviewed file; it does not prove authorship, authorization, or legal clearance. Release to the implementer only after the recorded handoff decision. If a reviewer is unavailable, produce a draft packet with review pending, not an approved packet.

### 6. Implement and verify independently

The implementer verifies the packet identity and allowed inputs, then uses the destination project's normal development workflow. Map requirements to implementation changes and tests. Record design rationale, dependency versions/licenses, contributor provenance, and deviations. Do not search for the original implementation or ask an AI to reproduce remembered source.

Build working vertical slices against the approved requirements. Test normal, boundary, malformed, stateful, and version-specific cases; add metamorphic/property checks where useful. Report coverage by requirement and evidence strength rather than equating passing examples with full compatibility. Do not reproduce vulnerabilities or unsafe behavior by default; record the compatibility tradeoff and obtain a scoped decision if necessary.

Send gaps back as behavioral questions with synthetic inputs. The investigator runs any authorized reference comparison in its own environment, the reviewer filters the response, and the implementer receives a versioned amendment. No unrestricted evidence lookup or raw stack/disassembly attachment crosses that loop. Re-review changed requirements and re-run affected tests.

### 7. Handle contamination without hiding it

If excluded material enters implementation context, stop work on the affected scope. Record when, how, who, which material identifiers, and affected files/commits; avoid reproducing restricted content in the clean log. Restrict access to affected artifacts and preserve the original audit trail. Do not delete evidence, rewrite history to disguise exposure, or certify that superficial rewrites removed the problem.

Have the reviewer assess the dependency blast radius, including tests, generated files, prompts, and design decisions. Resume affected implementation only under a documented recovery decision, normally with an unexposed implementer, a re-reviewed packet, and regeneration of affected work. If separation cannot be restored, state that the clean-room claim is unsupported. Unaffected, independently scoped work may continue if the review supports that boundary.

### 8. Review the actual release

Inspect the release source, binaries, assets, documentation, fixtures, dependency/SBOM inventory, bundled notices, and publication metadata. Check for restricted artifacts, original branding, unapproved interface material, license conflicts, missing obligations, and unexplained similarity. A reviewer may compare to restricted originals; do not feed those originals back to the implementer. Similarity scanners are investigative aids, never legal clearance or a percentage-based safe harbor.

Record separately: technical compatibility results, integrity of the separation process, unresolved legal questions, and release authorization for the exact artifact digest and distribution scope. Pending material rights questions block the affected release, not all unrelated engineering. Prepare a concrete review packet before requesting a decision. Do not invent counsel approval, attorney-client privilege, patent clearance, or a legal guarantee.

## Output Format

Use the destination project's documentation convention; default to org-mode for narrative records and YAML for manifests. Keep restricted material outside the implementation repository. Maintain the fields defined in [handoff and records](references/handoff-and-records.md), adapting locations without weakening access separation.

- Restricted store: intake, source/evidence register, exposure register, raw comparisons, review decisions, and incident records.
- Approved export: functional specification, permitted synthetic tests/fixtures, public reference list, manifest, and handoff decision.
- Implementation repository: original code, tests, requirement traceability, independent design notes, dependency/license records, and compatibility results.
- Review packet: exact release identity, completed and pending gates, exclusions, limitations, and decision owners. Restricted legal/provenance attachments remain in their restricted store.

Report what was actually produced and tested, the current role and separation limits, and the next unresolved decision. Never label an incomplete specification or unreviewed release as clean-room complete.

## Examples

### Binary file reader after REA

**Input:** “REA analyzed Acme Archive 2.4. Build a compatible reader; this chat contains the decompiler output.”

**Result:** This session stays investigator-side. It prepares a draft requirement such as `FMT-007: Given a synthetic header declaring 12 payload bytes but containing 3, parsing fails with the approved truncated-input category and emits no records`, with provenance retained in the restricted register. It exports no recovered parser or internal branch sequence. A separate reviewer approves the packet, then a fresh, access-isolated implementer writes and tests an original parser. Until then, status is `handoff pending`, not `implementation complete`.

### Approved protocol specification

**Input:** “Implement spec v3, packet digest verified, using these reviewer-approved synthetic vectors; you have no original target materials.”

**Result:** Verify the manifest and scope, implement the approved protocol requirements, and map each to tests. Ask the investigator a filtered behavioral question when a frame-ordering rule is unknown. A passing suite is reported as tested compatibility for v3; release review remains a distinct decision.

### A leaked fixture

**Input:** “The tests include a vendor source file; just remove the copyright and rename everything.”

**Result:** Reject that proposed cleanup, register the exposure, quarantine affected work, preserve evidence, and prepare a reviewed replacement fixture and recovery handoff. Do not present the exposed implementation as independently authored.

## Constraints

- Do not promise that following this skill makes a product legal or immune to claims.
- Do not use a general user authorization as proof of third-party rights, or treat REA evidence as a reuse license.
- Never launder code through paraphrasing, translation, tests, summaries, or another agent.
- Preserve attribution and license obligations for permitted third-party reuse; mark it separately from independently authored work.
- Do not bypass a required review by renaming a gate or asserting that self-review is independent review.
