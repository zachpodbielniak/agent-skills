# CLI and TUI clients

Read when adding command surfaces, terminal interaction, streaming output, or interactive session reset. Pair with [libraries and adapters](libraries-and-adapters.md); controllers and operation state belong below the frontend.

## CLI contract

Use `GOptionContext`/`GOptionEntry` for process options, include `-h`/`--help`, concrete usage examples, `--version`, and `--license` (AGPLv3 by default). Make subcommand discovery and validation share one command registry when commands are extensible. Define option precedence and reject unknown commands before starting expensive services.

Separate stdout results from stderr progress/errors. Define stable exit statuses and structured output when used in pipelines. YAML is the preferred configurable/export format; use JSON or framed JSON where an existing machine protocol requires it. Do not emit banners, spinners, ANSI sequences, or interactive questions into machine output. Check the relevant file descriptors with `isatty()`; terminal stdin does not establish terminal stdout. Help and version should work without credentials, a daemon, or GUI initialization.

Specify whether stdin is data or interaction. A piped document must not be consumed a second time by a prompt reader. Preserve argument boundaries, empty arguments, UTF-8, and filenames beginning with `-`. Do not put request payloads through shell interpolation.

## TUI composition

The session/controller owns messages, operations, command execution, and cancellation. The TUI owns editable input, history navigation, selection, scroll/follow position, panels, theme, and redraw scheduling. Keep panel-specific helpers in focused files; shared frontend-private state is acceptable, but core headers must not include curses types.

Drive terminal input and async completion from a compatible main-loop integration. Never do a blocking input read, file load, or provider request on the loop thread: it stops streaming updates, redraw, and cancellation. Run them on workers per [main-loop offload](main-loop-offload.md). Coalesce repeated model changes into one pending redraw; after drawing, clear the pending state. Use dirty blocks or regions when helpful, with a full redraw for resize/theme changes. A timer used only for animation must stop when no active operation needs it.

Render from the canonical observable model rather than a second text history. Keep display-cell width separate from byte offsets, handle combining/wide characters using the chosen terminal library, and clamp windows and cursors on tiny dimensions. Preserve a user's scroll position; follow new output only when already at the live edge or when explicitly resumed. Share that rule across panels.

## Interrupt, reset, and shutdown

| Transition | Required result |
|------------|-----------------|
| Interrupt active request | Cancel owned operation; restore input usability; preserve documented partial output |
| Reset session | Prepare replacement first; failure leaves current session usable |
| Replace session | Disconnect old callbacks, retire/cancel old work, swap controller, bind new signals, clear frontend drafts/navigation as intended |
| Close TUI | Stop sources/input watches; cancel and drain owned completions; restore terminal mode and cursor |

Use a session generation or source identity check for callbacks that may complete after replacement. A late completion cannot append into the new session. Clearing an external session ID may also require clearing a separate resume/continue option. Disconnecting signals before cancellation matters because cancellation can trigger callbacks.

Terminal restoration belongs on normal error and exit paths. Integrate supported Unix signals through the event loop; do not perform arbitrary GObject/curses work inside a raw signal handler. A terminal library's cleanup does not reap outstanding child processes.

## Example: stream a job without terminal coupling

`dockctl run --format=yaml` writes only the final job result to stdout and returns nonzero on failure. `dock-tui` uses the same async start operation, observes progress blocks, and coalesces redraws. Pressing interrupt cancels the operation; starting a new session cannot display the old operation's late output. A piped CLI invocation never starts curses.

## Verification

Exercise help/version without a configured service, unknown commands, stdin piping, redirected stdout, nonzero subprocess status, and stable structured output. Test the controller headlessly. A supported noninteractive render/dump mode can exercise argv -> fixture provider -> parser -> events -> model -> output end to end without a terminal; assert the composed result, not just isolated units. Use a PTY fixture for input/resize/terminal restoration where available, including a very small terminal, Unicode, cancellation, and reset with a late callback. Report an unavailable PTY integration separately from model tests; an ordinary pipe cannot verify raw terminal cleanup.

Use the project's chosen terminal library; common Fedora build packages are `ncurses-devel` for curses/panel and `readline-devel` for a readline CLI. Keep them off library-only consumers; see [dependencies](dependencies.md).
