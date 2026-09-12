# Verification without running the real world

Read when validating any new/changed command. Test the observable contract and failure boundary; do not add elaborate infrastructure to a low-impact wrapper.

## Static checks

Run `bash -n` and ShellCheck on all changed Bash files, including extensionless entrypoints, templates intended as Bash, and sourced helpers. Respect the target's explicit source paths; prefer inspectable source directives or configured paths over blanket warning suppression. ShellCheck-clean code can still have incorrect status, race, and interaction semantics.

For a standalone script, list Fedora packages `bash` and `ShellCheck` plus utilities actually used (`coreutils`, `gawk`, `ripgrep`, `yq`, `util-linux` for `flock`, `parallel`, or `moreutils` as applicable). A small test harness commonly needs `diffutils` and `make`. Report missing dependencies; do not install them or automatically run inside a container.

## Fixture matrix

| Changed behavior | Tests that matter |
|------------------|-------------------|
| Parser | Help/license without prerequisites, missing value, unknown option, `--`, extra operands |
| Filter | Empty input, blank lines, whitespace/backslashes, Unicode, final unterminated line |
| Wrapper | Exact argv including empty values, descriptor behavior, child failure status |
| Predicate | True, false, malformed input, operational failure |
| File/cache | Failed generation preserves old output, scoped cleanup, concurrent readers |
| Retry/jobs | Bounded attempts, final error, mixed child results, cancellation/reaping |
| Config/stages | Wrong YAML kind, explicit false/zero, required-stage failure, rerun and markers |
| Shared helper | Source without effects, missing optional environment, use in a conditional caller |

Use `mktemp` fixture roots and configurable paths. Stub external commands through a controlled PATH or an explicit command seam, recording argv without losing word boundaries. Set only the environment needed and sanitize inherited build flags, shell initialization variables, and exported functions where they affect the test. A stubbed `sudo` is insufficient if some code still calls the real privileged binary by absolute path.

Do not run a source utility just to see its help until inspection establishes that help is effect-free. Prefer testing an adapted helper/fixture over invoking live OS builds, boot hooks, mail, credential stores, network calls, or user data operations. For interactive behavior use a separate PTY/terminal test; pipes cannot establish terminal restoration.

A runner counts actual tests, returns nonzero on failures, and names skipped integrations. Under `set -e`, use explicit conditionals to accumulate failures; checking `$?` after an unguarded failing command may be unreachable. Verify failure propagation with a known failing fixture, not just a passing suite.

## Example and completion

For the bundled line filter, execute its actual template with controlled stdin and compare output files, preserving trailing newlines. Test rejected invocations and stderr as well as successful output. For a command family add these checks to `make tests`; for a trivial wrapper, direct syntax/lint and a stub-child invocation may be sufficient. Report exactly which behavior was exercised and which live integrations were not run.
