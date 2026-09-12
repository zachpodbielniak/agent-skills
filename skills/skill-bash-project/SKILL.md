---
name: skill-bash-project
description: >
  Write or fix Bash scripts, filters, wrappers, and small multi-script tools with reliable CLI, quoting, failures, state, and ShellCheck. Use for Bash implementation and shell workflow changes.
---

# Skill: Bash Project

## Description

Build small, composable Bash commands first. Grow into shared helpers and explicit stages only when the work needs them. These principles come from personal command collections and larger shell orchestration systems; an ordinary script does not inherit an OS build's privileged environment, directory tree, or deployment machinery.

## When to Use

- Write or change a Bash utility, stdin filter, command wrapper, file-processing pipeline, or shell function.
- Fix quoting, argument parsing, exit status, pipelines, traps, temporary files, cache publication, retries, or background jobs.
- Organize a small Bash command family, sourced helper library, or ordered automation workflow.
- Add meaningful shell fixtures and ShellCheck integration for changed behavior.

Generic project scaffolding, POSIX-only shell, and application logic better implemented in the target's existing language do not activate this skill. For dotfiles placement use the target's Stow layout; this skill's Bash instructions are self-contained.

## Instructions

### 1. Inspect and choose the smallest shape

Read applicable instructions, the actual script source, its callers, and nearby tests. Resolve symlinks before editing: a command under `~/bin/scripts` may be an individual link into a dotfiles repository even when the containing directory is real. Edit the managed source in the project's worktree, not a generated wrapper or installed copy. Do not read credential files while researching source.

| Need | Default shape |
|------|---------------|
| One transformation or existing command adapter | One executable file with a few cohesive functions |
| Repeated operations in the current editor/shell | Existing function, editor command, or CLI integration |
| Several commands sharing real policy | Thin commands plus a small sourced library |
| Ordered, resumable orchestration | Explicit stages, validated configuration, state ownership |

Keep Bash for process/file/stream composition. If the task becomes a long-lived concurrent service, complex structured data engine, or large interactive application, use the project's existing C/GLib boundary rather than building a framework in shell. Do not switch languages merely because a script is longer than a preferred line count.

### 2. Load only the relevant references

Always read [shell contracts](references/shell-contracts.md). Choose the remaining guides by behavior:

| Work | Reference |
|------|-----------|
| Options, help, stdin/stdout, command/editor wrappers | [CLI and composition](references/cli-and-composition.md) |
| Lines, filenames, YAML, quoting and command boundaries | [Streams and data](references/streams-and-data.md) |
| Temporary files, caches, locks, retries and children | [State and processes](references/state-and-processes.md) |
| Sourced helpers, stage order, variants, larger workflows | [Growing a shell tool](references/growing-a-shell-tool.md) |
| Syntax, ShellCheck, fixture tests and integration scope | [Verification](references/verification.md) |

For a new line filter, adapt the complete [line-prefix template](templates/line-prefix.sh.template). It is a working example, not a required parser framework: retain only options and behavior that fit the requested command. Read it before copying and update its help/examples to match the resulting tool.

### 3. Implement the whole command contract

Use Bash 5+, TAB indentation with four-column width, `function_name () {` layout, lowercase snake_case functions/locals, and explicit `then`/`do` lines. Preserve an existing executable's name and invocation compatibility; use the surrounding kebab-case or underscore naming convention for new commands. Add comments explaining assumptions, failure handling, and non-obvious transformations.

Use `#!/bin/bash` for host scripts following this collection's convention, or the target's established Bash shebang. Do not label Bash code `#!/bin/sh`. New executable scripts normally use `set -euo pipefail` with explicit checks at fallible boundaries; sourced libraries leave caller options alone. Strict mode is not a substitute for checking failures.

Provide `-h`/`--help`, `--license` (AGPLv3 by default), usage examples, and documented arguments, output, and exit behavior. Help/license must work before optional dependency checks, stdin reads, file creation, or external service access. Forward arguments as arrays/`"$@"`; use `exec` for a wrapper with no post-processing. Keep stdout usable in pipelines and send diagnostics to stderr.

Do not source `.bashrc` or assume aliases/shopt settings in a standalone script. Reuse `_have` and `_source` when the existing helper library provides them; source only that narrow trusted library. Report needed packages instead of installing them or automatically entering a container. Prefer Emacs/cmacs integration, CLI tools, GNU utilities, `yq` for YAML, and Podman where a container is actually required.

### 4. Verify and integrate proportionately

Run `bash -n` and ShellCheck on new/changed shell code, including extensionless files. Exercise a realistic invocation and the changed failure boundary. For state, process, or parsing changes add fixture tests using private paths and stubbed external commands; never run a live maintenance/build script merely to inspect it. See [verification](references/verification.md).

Update relevant help and org documentation alongside behavior. A one-file utility usually needs help plus focused tests; create a Makefile/test tree only for an actual command family or when the repository uses one. Existing build targets remain authoritative; for a new small project `make tests` must execute checks, not just discover files.

## Output Format

- Requested executable/function and any genuinely shared helpers, with accurate help, licensing, and failure behavior.
- Relevant tests/docs and build integration; no empty framework directories or mandatory deployment setup.
- Concise report of checks run, dependency packages, and any untested external integration.

## Examples

| Input | Result |
|-------|--------|
| “Prefix each input line, including a final unterminated line.” | One streaming command, literal prefix handling, no output for empty input, parser/data fixtures. |
| “Wrap this CLI with a default workspace.” | Minimal parser plus argv array and `exec`; spaces and child exit status survive. |
| “Cache successful output for ten minutes.” | Validated duration and cache key, private temporary output, atomic publication, explicit failure/status and concurrency policy. |
| “Split this maintenance script into ordered steps.” | One orchestrator, cohesive sourced helpers or child stages, validated config, explicit required/optional failures, mocked effects. No OS-specific deployment tree. |

## Constraints

- Preserve existing authorization and unrelated files; a script example does not authorize host changes, publication, or starting services.
- Do not use `eval` to compensate for lost argument boundaries, blanket `|| true` to claim success, or blanket cleanup of paths the command does not own.
- Treat examples as patterns to adapt and verify; do not reproduce legacy quoting, parsing, or error-handling defects merely because they occur in working scripts.
