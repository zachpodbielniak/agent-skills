# CLI, pipelines, and wrappers

Read for user-facing options, filters, predicates, editor commands, and child-command adapters.

## Parse once, before effects

Use a `while`/`case` parser for short and long options. Define whether flags stop at the first operand; examples must match that choice. Accept `--` to end your parser. Check an option's value exists before reading `$2` or shifting twice. Distinguish missing from deliberately empty values. Reject unknown options and extra operands; a typo must not quietly become a default.

Handle help/license before dependency probes, stdin consumption, configuration creation, or expensive initialization. Use literal heredocs for static text and `printf` for data; runtime help should show the command's actual name where useful. An option table that cannot be reached without a required operand is broken help.

For wrappers distinguish your options from the child's. Parse only your prefix, then forward the remainder unchanged. `command_args=(tool --workspace "${workspace}"); exec "${command_args[@]}" "$@"` preserves word boundaries and child status. Do not flatten argv into `$*` or a string and split it again. Use post-processing only when you genuinely need to inspect/transform output or perform cleanup; then preserve child status explicitly.

## Stream and interaction contracts

| Surface | Contract |
|---------|----------|
| Filter | stdin/file data -> stdout data; stderr diagnostics; documented empty/EOF behavior |
| Predicate | Exit status answers the question; operational errors distinguishable from false |
| Wrapper | Child receives exact argv, appropriate environment and descriptors, and status |
| Interactive selector | Choices from data input; user interaction on a terminal; cancellation defined |
| Stateful command | Explicit destination and failure/partial-output semantics |

Never log banners, progress, or color to a machine-data stream. Honor `NO_COLOR` and test the descriptor you actually color, not merely whether stdin is a terminal. If stdin carries filenames/data, a prompt must use a separate controlling terminal or a documented noninteractive policy. EOF/timeout is not implicit authorization for a destructive operation.

Keep editor integration at the boundary. Respect the existing editor resolution and prefer the established Emacs/cmacs wrapper. Test inside-editor, SSH/headless, local graphical, and piped-editor cases only when editing that resolver. A generic filter should work through an Emacs region command or a shell pipeline without knowing editor internals. Do not source the entire shell profile just to obtain one function.

For a transparent application launcher, an `exec` is often the whole implementation. Provide your wrapper's help/license without assuming the child is installed; document how to forward the child's own help when flags overlap. Preserve explicit container/Flatpak wrappers where requested, but missing dependencies do not imply container re-execution.

## Example

A `workspace-run --workspace DIR -- COMMAND ARG...` wrapper checks its workspace and command, then calls the command using an argv array. It accepts an empty argument and a filename containing spaces literally. A fixture command records each argument as a NUL-delimited record and exits 7; the wrapper must return 7. No real application needs to start for this check.
