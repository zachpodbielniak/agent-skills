#### `AGENTS.md`

Generate project-level AI agent instructions as `AGENTS.md`, never `CLAUDE.md`. `AGENTS.md` is the single source of truth. A tool that reads only `CLAUDE.md` gets a one-line shim whose whole content is `@AGENTS.md`; never put instructions in the shim or duplicate them between the two files. Always include the Event Loop, Workflow, and Versioning sections below unchanged apart from `{project}` names and the roadmap reference; they are mandatory policy for every project this skill scaffolds.

The Event Loop section is also the note to add to an **existing** project's agent instructions when you work on loop-driven code there and the rule is missing (see [main-loop offload](../main-loop-offload.md)). Add it to `AGENTS.md`; only when the project has nothing but a legacy `CLAUDE.md`, add it there instead of migrating the file.

````markdown
# {project} — Project Instructions

## Build

```bash
make                    # Release build
make DEBUG=1            # Debug build
make DEBUG=1 ASAN=1     # AddressSanitizer
make test               # Run tests
make show-config        # Show build configuration
make check-deps         # Verify dependencies
make print-deps       # Print required Fedora packages
```

## Code Style

- C standard: `-std=gnu89` (K&R-compatible)
- Comments: `/* */` only — never `//`
- Indentation: TAB (4-space width)
- Naming: `{Prefix}PascalCase` for types, `{prefix}_snake_case()` for functions, `{PREFIX}_UPPER_CASE` for macros
- Memory: use `g_autoptr()`, `g_steal_pointer()` — avoid manual ref/unref where possible
- Headers: include only `<{project}.h>` — individual headers have `{PREFIX}_INSIDE` guards
- GObject Introspection: all public API must have GTK-Doc comments with transfer/nullable annotations

## Key Files

- `src/{project}.h` — Umbrella header (include only this)
- `src/{project}-types.h` — Forward declarations
- `src/{project}-error.h` — Error domain and codes
- `src/core/{project}-app.h` — Main application type
- `config.mk` — Build configuration
- `rules.mk` — Build rules
- `Makefile` — Build orchestration

## Testing

- Framework: GLib GTest (`g_test_*`)
- Test files: `tests/test-*.c`
- Run: `make test` or `LD_LIBRARY_PATH=build/debug ./build/debug/test-app`

## Event Loop

- The main-loop thread only dispatches callbacks and applies finished results. It never does I/O (file, network, IPC, subprocess, database), never waits (`_sync` calls, `g_usleep`, nested main-context iteration), and never does compute-intensive work (large parses, hashing, compression, big sorts).
- That work runs on a worker thread: `GTask` + `g_task_run_in_thread()`, a libdex thread-pool scheduler (never blocking work in a fiber on the main scheduler), a bounded `GThreadPool`, or a dedicated I/O thread with its own `GMainContext`. Workers get copied inputs and never touch loop-owned state; the completion applies the result on the loop after re-checking the entity and generation.
- This covers every loop callback: signal handlers, idles, timeouts, D-Bus methods, HTTP routes, MCP tool handlers (use deferred tools), and GTK actions. Moving a blocking call into `g_idle_add()` or a timeout does not fix it, and small or "fast" I/O is not an exception.
- Every loop-facing operation that does I/O has a test that stalls the dependency and asserts that a heartbeat on the loop keeps firing.

## Workflow

- Work happens in a git worktree under `trees/<name>` on its own branch (`git worktree add trees/<name> -b <branch> master`), never in the main checkout.
- Commits follow Conventional Commits (`feat(scope): ...`, `fix`, `docs`, `test`, `refactor`, ...). Do not push unless asked, except that a version bump is always pushed with its tag (see Versioning).
- Never mutate the host system to get a package: report the Fedora package name instead and add it to `docs/building.org`.

## Versioning

The version lives in `config.mk` (`VERSION_MAJOR`, `VERSION_MINOR`, `VERSION_MICRO`) and every release on master carries an annotated tag `v<MAJOR>.<MINOR>.<MICRO>` (e.g. `v0.1.0`) on the commit that sets it. `v0.0.1` is the initial scaffold.

- **Micro** (+1): every change landing on master that changes what is built: bug fixes, patches, small features, options, polish (`fix`, `perf`, small `feat`, `refactor`). Changes that touch only docs, tests or tooling (`docs`, `test`, `ci`, `chore`) do not bump; they ride with the next release.
- **Minor** (+1, micro back to 0): a major feature: a new subsystem, a milestone, or anything that breaks compatibility with earlier versions (config keys, plugin/module API, hook values, GIR API).
- **Major**: never bumped without asking the user first.
- `API_VERSION` (GIR namespace / pkg-config name) and the shared-library soname are separate and not changed by these bumps.

One bump per landing, the highest kind it contains: an integration that merges several branches bumps once (minor if any is a major feature, else micro).

- **Every landing is released at once.** Each landing on master that changes the build bumps micro (or minor), is tagged and pushed immediately; nothing that changes the build waits on master untagged for a later release.
- **Milestones set the minor.** When `docs/roadmap.org` assigns versions to milestones, a milestone's completion bumps the minor to the version the roadmap gives it, micro back to 0. Branches merged before the milestone completes are micros of the previous minor. Tag the milestone right after `make clean all` and `make tests` (and `make gir` when the project generates GIR) pass with zero warnings; long opt-in suites run afterwards, and every fix they need lands as its own tagged and pushed micro.
- **Merging a branch** (the usual case): bump in the merge commit itself, so the tag marks the merge and the branch never carries a version:

  ```bash
  git merge --no-ff --no-commit feat/x     # resolve conflicts if any
  $EDITOR config.mk                        # bump VERSION_MINOR or VERSION_MICRO
  make clean all && make tests             # the targets the change needs
  git commit                               # merge message names the new version
  git tag -a v0.2.0 -m 'v0.2.0'
  git push origin master v0.2.0
  ```

  Fast-forward merges have no commit to hold the bump; use `--no-ff`. A merge that lands only docs/tests may fast-forward and is not tagged.
- **Working directly on master**: bump `config.mk` in the change's own commit (or, for a run of commits, in the last one), then tag that commit and push it with the tag.
- Tag only a commit whose `config.mk` matches the tag, after its build and tests pass; never move or delete a pushed tag; a broken release is fixed by the next micro.
````

Adapt the Key Files list to the selected mode; keep Event Loop, Workflow, and Versioning intact. A project whose roadmap has no milestone versions drops only the "Milestones set the minor" bullet.
