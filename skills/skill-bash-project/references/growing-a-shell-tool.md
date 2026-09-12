# Growing beyond one script

Read only for multiple commands sharing policy or a workflow with genuinely separate stages. Reuse the organizing principles of larger systems without copying their privileged execution assumptions.

## Small structure first

A single command can keep `usage`, parsing, helpers, and `main` in one file. Split when functions form an independently useful boundary, not at an arbitrary line count. For a command family, a possible layout is `bin/` for entrypoints, `lib/` for sourced helpers, `tests/` for fixtures, and `docs/` for org documentation. Add `steps/` and `data/` only when the workflow needs staged operations or configuration.

Sourced helper files are APIs: document inputs, output, status, global state, and required tools. Prefix public helpers for a command family. Reuse `_have` for optional command checks and `_source` for intentionally optional trusted helpers when already defined; required libraries must fail clearly if missing. Do not conceal absence behind an optional-source helper and fail later with an unknown function.

Separate definitions from initialization. A large system's common file may perform environment queries at source time; a reusable library should move those into explicit initialization so help, tests, and unrelated commands do not acquire those effects. Do not source installed OS headers as a dependency of an ordinary personal utility.

## Ordered stages

One orchestrator owns stage discovery/order, configuration, execution mode, logging, and aggregate outcome. Explicit lists are easiest to review. Numbered filenames are suitable where order is intentional: set a stable ordering policy, handle an empty stage set, and distinguish libraries from executable steps. A file named `99-common.sh` is not automatically a runnable final stage.

Run child steps with `bash "${step}"` when isolation is desired; changes to variables/cwd do not propagate. Source only trusted steps specifically designed to share shell state, and document that contract. Prefer passing arguments and narrow environment values over hidden globals. Do not replace an explicit dispatcher with `eval` of a user-provided subcommand name.

Validate configuration before effects. Define precedence among built-in defaults, configuration, environment, and CLI; preserve explicit false/zero values. Centralize variant/capability decisions so step scripts consume resolved values rather than each inventing detection rules. Validate combinations and unsupported architectures explicitly instead of treating every unknown machine as x86_64.

For required stages, stop with the stage's failure status and context. Optional stages need a documented skip/failure policy and visible reporting. Completion markers are written only after the promised outcome; a marker's existence alone is insufficient when inputs or versions changed. Make resumed/repeated operations check actual state and preserve user overrides.

## Reuse commands through recipes

Use a justfile for recurring commands and discovery; keep complicated shell logic in scripts. Split imported recipe files by responsibility when the command catalogue grows. Use GNU Make for build/generated-file dependencies and the existing `tests` convention. Do not bury an OS-sized framework in a single Make recipe or introduce Make just for a three-line wrapper.

Distinguish planning from execution. A dry-run should render the same validated operation/argv that execution uses, without creating files, escalating privileges, or contacting services. Make's `-n` is not a universal sandbox: parse-time shell expansions and recursive recipes may still execute. Inspect recipes before using it for verification.

## What stays specific to an OS

Image assembly, boot hooks, root filesystem overlays, package installation, service-manager units, deployment rollbacks, and hardware variants belong to an OS workflow. The reusable lessons are explicit stages, configuration validation, scoped state, truthful status, and testable command boundaries. An ordinary Bash project does not gain `sudo`, hardcoded `/usr` paths, automatic service startup, or a container build by adopting those lessons.

## Example

Three report-maintenance commands share path resolution and YAML validation in a library. A fourth command orchestrates collect -> validate -> publish, calls stages as subprocesses, preserves the last good report on failure, and supports temporary fixture paths. A justfile exposes those commands. Re-running publish is safe; no boot/install framework is created.
