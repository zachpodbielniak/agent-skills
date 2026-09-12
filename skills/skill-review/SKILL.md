---
name: skill-review
description: >
  Review and fix changes, including missing meaningful tests and documentation. Use for code, branch, or PR reviews; complete routine repairs and PR integration unless review-only is requested.
---

# Skill: Review

## Description

Review changes for correctness and fit with the project's conventions, then fix routine problems instead of handing back a checklist. Evaluate documentation and tests as part of every review and add or correct them when needed. For a PR, carry scoped repairs through validation, publication to its source branch, and merge into its actual target. Escalate substantial work or a concrete impediment to safe completion, not an ordinary missing test or documentation paragraph.

## When to Use

- Review a diff, branch, commit, PR/MR, or a specified part of a codebase.
- Address review feedback, assess test/documentation coverage, or finish routine review repairs.
- Review only when the user explicitly requests findings-only, no edits, or another constrained mode.

## Prerequisites

- An identifiable review target and repository access. For a PR, access to its source/target branches, checks, and merge state.
- The project's instructions and test/build tools. Missing permissions or tools must be reported accurately, not assumed available.

## Instructions

### 1. Establish scope and mode

Read repository instructions, status/worktrees, the requested diff, relevant callers, nearby tests, docs, and build targets. Resolve a PR's source repository/branch, target branch, and current head commit from forge metadata; do not assume `master`, `origin`, or a same-repository branch. Use the configured forge CLI/API; load the available forge skill when needed.

Default to **review and repair**. “Review only,” “do not edit,” “do not push,” and “do not merge” override the corresponding steps. Apply instructions together: no-merge still permits requested review fixes, while findings-only permits no edits. Do not ask again for actions already authorized.

Using this workflow to review a PR authorizes scoped repair commits, a normal push to that PR's source branch, and merge into its recorded target after validation, unless the user restricts those actions. A local code/diff review authorizes routine local repairs but does not imply a remote push or PR merge. Follow a separately invoked worktree-to-master workflow for local integration.

Preserve unrelated changes. Use an isolated worktree for tracked branch/PR repairs. For an uncommitted diff, first establish exactly which changes belong to the review; never stash, commit, overwrite, or discard unrelated work to make the checkout clean. If the target cannot be inferred, ask only for the missing identity/scope and continue independent inspection.

### 2. Assess behavior, documentation, and tests together

Trace changed behavior end to end, including error paths and affected public contracts. Apply the target's language, ownership, security, concurrency, build, and compatibility rules. Read the actual implementation rather than treating a PR description or existing test name as proof.

Use [documentation and test assessment](references/docs-and-tests.md) for every review. Determine what users/maintainers need to know, which claims the tests actually establish, and whether the runner executes them. Check existing coverage before adding more. Documentation-only changes need appropriate document/structure checks; trivial formatting changes do not need artificial behavior tests.

Separate confirmed defects from uncertainty and optional preferences. Fix a straightforward bug even if its consequence is severe; severity alone does not make its repair substantial. Avoid broad cleanup, speculative rewrites, and style churn outside the reviewed change.

### 3. Repair routine gaps immediately

Implement clear fixes and their supporting tests/docs in the same change. Examples include a missing regression test, invalid error propagation, an omitted build registration, a stale help example, missing ownership annotations, or a small documented configuration option. Use the existing test framework and documentation format; new project docs default to org-mode. Do not leave “please add tests/docs” as a blocking finding when you can add them correctly yourself.

Escalate work that needs a product decision, material architecture redesign, a broad compatibility/migration plan, or substantial new infrastructure. Explain the concrete impact, evidence, completed repairs, remaining work, and the smallest decision needed. File/line count alone is not a threshold. Continue independent routine repairs while that decision is pending.

A narrow but unresolved safety issue, unavailable required check, missing branch permission, or mandatory approval is a concrete completion blocker even if the fix is small. Report it as such; do not label it substantial engineering work or pretend a merge occurred. Never bypass checks or merge a known unresolved defect to avoid flagging a PR.

### 4. Verify the repaired result

Run required project checks plus relevant behavioral tests, builds, and documentation/schema generation. Inspect runner semantics and report build-only or skipped checks accurately. Fix warnings properly; do not weaken assertions, lower warning levels, disable CI, or mark tests skipped to make a review pass.

Review the final diff again, including your repairs. Ensure tests fail for the relevant bad behavior where practical, required docs agree with the implementation, and unrelated files are untouched. Run `git diff --check`. Commit only review-owned repairs with coherent Conventional Commits where the workflow calls for commits.

### 5. Finish the selected integration

For PRs, read and follow [PR completion](references/pr-completion.md): update the PR branch normally, validate the exact repaired head against its current target, honor repository protection/approval requirements, merge using its permitted method, and verify the result. Do not stop after an advisory comment or local commit when authorized integration remains possible.

For local reviews, deliver the scoped repairs and verification; perform merge/cleanup only under the selected local workflow. In review-only mode, deliver actionable findings without edits or integration. If no changes are needed, say that and still report what was inspected and checked.

## Output Format

- Concise account of fixes made, documentation/test coverage assessed, and checks actually run.
- For PRs: repair commit/head, actual merge outcome/target, and remaining blockers if any.
- Only unresolved substantial findings or concrete blockers need escalation; report routine completed fixes without demanding another approval for them.
- Respect explicit findings-only mode with file/line evidence, impact, and suggested correction.

## Examples

| Input | Result |
|-------|--------|
| “Review this parser PR.” | Fix a clear empty-key bug, add the regression case and configuration docs, run checks, push the repair commit to the source branch, and merge the verified PR into its target. |
| “Review this CLI change; don't merge.” | Add missing option/help coverage and fix the help text; validate and publish scoped PR repairs if applicable, leaving the PR open. |
| “Review only; no edits.” | Assess code, docs, and tests; report evidence and required corrections without modifying files or merging. |
| “Review this schema migration.” | Complete clear local repairs; flag a data-loss/backfill decision requiring a migration plan, explain what is missing, and retain the PR until resolved. |
| “Review this docs-only PR.” | Correct broken examples/links and run relevant documentation checks; do not invent code tests. Merge when checks and repository requirements permit. |

## Constraints

- User constraints and higher-priority authorization rules override defaults; do not expand a review into unrelated work.
- Do not force-push, reset another contributor's branch, bypass protection, or delete their branch/worktree to finish a review.
- Do not post external comments/review messages unless authorized; repair commits and permitted merge operations need no redundant commentary on the forge.
- A successful review is not proof of exhaustive correctness; name material untested boundaries and genuine blockers honestly.
