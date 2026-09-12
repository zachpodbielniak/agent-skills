# Complete a PR review with repairs

Read when the review target is a PR/MR. Use the repository's supported forge tools and merge policy; these instructions describe the workflow without assuming one forge or command syntax.

## Identify the actual branches

Read source repository, source branch, target repository/branch, PR state, and head SHA. Fetch the relevant refs and preserve existing checkouts. For a fork, do not push to the target repository's same-named branch by mistake. Work from the PR head in an isolated task worktree and record its starting SHA.

Inspect the diff against the actual target and follow relevant context beyond changed lines. A review of one PR is not authorization to merge unrelated pending changes. Never run scripts from the PR merely because their filenames suggest “tests”; inspect commands and external effects first.

## Publish repairs without overwriting contributors

Commit scoped fixes, tests, and docs together or as coherent small commits. Immediately before pushing, fetch/recheck the source branch. If it advanced, integrate the new commits without rewriting history, reassess affected behavior, and rerun relevant checks. Resolve conflicts only when the intended result is clear. Use a normal push to the confirmed source branch; a rejected push is a signal to refresh, not to force.

If you cannot write to the PR source, preserve the repair commit/branch and report the permission boundary. Prepare a permitted alternate repair branch if useful, but do not claim the original PR includes those repairs or merge its unfixed head. No extra approval is needed for already-authorized scoped fixes; unavailable access is not an engineering finding against the author.

## Verify the result that will merge

Read the source head and target head again after publication. Run or observe required checks for the repaired SHA, not an earlier green commit. Evaluate the combined source/target result through the repository's required up-to-date branch, test-merge, or merge-queue mechanism. If the target or source moves, use that mechanism again and revalidate affected integration before merging.

Respect approvals, required status checks, draft state, unresolved material discussions, and branch protections. Do not dismiss reviews, resolve someone else's conversation, disable a check, or use an administrative bypass to achieve a green state. A missing ordinary test/doc that you have now supplied should no longer be presented as an open blocker; required human/forge approval remains a separate completion condition.

Merge with the permitted method when ready, using an expected-head condition if supported. If approval/checks are pending, continue useful authorized work or monitor within the session as practical; report the exact pending condition when you cannot complete. Do not report queued auto-merge as an already completed merge.

## Confirm and clean up

Verify the forge reports the PR merged into the intended target and record the merge commit/result. Squash/rebase merges may not preserve the repair commit as an ancestor, so use the forge's merged-head/result metadata and resulting target content instead of relying only on an ancestry check. For a local merge workflow, use its normal ancestry check.

Inspect task-owned worktree contents, including untracked/ignored artifacts, before removal. Remove only worktrees and temporary local branches created by this review after their changes are preserved/integrated. Do not delete a contributor's remote branch unless explicitly requested or the separately authorized repository workflow requires it. Retain useful repair artifacts when blocked.

## Example

A PR targets `release/2.x` from a fork. Add the missing parser regression and option docs to a local branch based on that fork's PR head, push normally to its source branch when permitted, and verify checks on the new SHA. Merge into `release/2.x`, not local `master`. If the fork denies write access, retain the repair commit and report that the PR still lacks it; never merge the unfixed source just because the repair exists locally.
