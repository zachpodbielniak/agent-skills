---
name: skill-git-worktree
description: >
  Complete tasks in a Git worktree with conventional commits, docs and tests as needed, then merge to master and clean up. Use when asked for the worktree-to-master workflow.
---

# Skill: Git Worktree

## Description

Carry the requested task through implementation, verification, conventional commits, local merge to `master`, and cleanup of the task's worktree and branch. Invoking this workflow authorizes those local steps without another confirmation; explicit user instructions override its defaults.

## When to Use

- The user invokes this skill with a coding or documentation task.
- The user asks to work in a worktree, add docs and tests, merge when done, and clean up.

## Prerequisites

- Git, an existing repository, and the tools required by that project's checks.
- A concrete task; if none is supplied, ask what to implement.

## Instructions

1. **Inspect the repository.** Read applicable project instructions, check `git status --short` and `git worktree list`, and identify the repository root and destination checkout. Default to the existing local `master` branch; honor an explicitly requested destination. If `master` is absent and no destination was specified, ask which branch to use. Preserve unrelated changes and worktrees.
2. **Create an isolated worktree.** Choose an unused task branch such as `fix/config-parser` and an unused path under the repository root's `trees/` directory. From that root, use `git worktree add -b fix/config-parser trees/config-parser master`, adapting the names and destination. Keep `trees/` out of commits using the existing ignore rule or a local Git exclude. Record the exact task branch and path; do all task edits there.
3. **Complete the task.** Follow project conventions. Update documentation alongside behavior, interface, or workflow changes, and add or adjust meaningful tests for changed behavior and bug fixes. Documentation-only changes need the relevant document or structure checks, not artificial code tests. Use the project's documentation format; default to org-mode for new documentation under `docs/`.
4. **Verify and commit.** Run the required project checks and relevant tests/builds; fix failures and warnings caused by the change. Review the diff, run `git diff --check`, and stage only task files. Make coherent Conventional Commits using `<type>[optional scope]: <description>`, for example `fix(parser): reject empty configuration keys`; use `!` for breaking changes. Do not claim checks passed if they were unavailable or failed.
5. **Integrate the current destination and validate.** If `master` has advanced, merge it into the task branch, resolve conflicts whose intended outcome is clear, and rerun affected checks on the combined result. Use a conventional merge message, such as `chore(merge): integrate master into config-parser`. If a conflict requires a product decision or required checks cannot pass, retain the worktree and report the precise blocker.
6. **Merge locally.** Ensure the task worktree and destination checkout are clean. Use the existing checkout of `master`; if none exists, create a temporary destination worktree at another unused path under `trees/`. Run `git merge --ff-only fix/config-parser` there. If the destination moved again, repeat integration and validation before retrying. Never reset or overwrite the destination to force a merge. Verify `git merge-base --is-ancestor fix/config-parser master` succeeds.
7. **Clean up and report.** From outside the task worktree, inspect its status including untracked and ignored files; preserve any valuable artifacts before removal. Run `git worktree remove` with the exact recorded path, then `git branch -d` with the task branch name. Remove any temporary destination worktree created by this run as well, retaining `master`. Confirm cleanup with `git worktree list` and report the commit, checks, merge destination, and cleanup status.

## Output Format

- Requested changes, supporting docs/tests as needed, and conventional commits integrated into the local destination branch.
- Task worktree and task branch removed after verified integration; retained with a clear reason when blocked.
- A concise completion report that names any checks not run.

## Examples

**Input:** "Use skill-git-worktree to reject empty configuration keys."

**Result:** Create `trees/config-parser` on `fix/config-parser` from `master`; fix the parser, add a regression test, and update `docs/configuration.org`. Run the project's checks, commit as `fix(parser): reject empty configuration keys`, integrate any intervening `master` changes and validate them, then fast-forward `master`. Remove `trees/config-parser` and delete `fix/config-parser` after confirming the commit is in `master`.

## Constraints

- Do not push unless the user requests it; merging here means a local merge.
- Never discard, stash, commit, or clean up someone else's changes or worktrees.
- Never use forced worktree removal, forced branch deletion, destructive resets, or blanket directory deletion to finish cleanup.
- Do not stop at implementation or a commit when validation, merge, and cleanup can still be completed within the authorized scope.
