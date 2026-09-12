# Shell contracts and failure semantics

Read for every Bash task. Define what each function takes, writes to stdout/stderr, changes, and returns. A predicate normally returns 0 for true and 1 for false; an operational failure may need another status. Do not confuse a printed boolean with shell success.

## Scope and runtime

Use `local` variables in functions and quote expansions. Assign command-substitution results separately from `local`/`readonly` declarations so the declaration builtin cannot hide the command's status. Use named constants sparingly; mutable script state stays lowercase. Avoid reusing special variables such as `PATH`, `HOME`, `UID`, `RANDOM`, `SECONDS`, or `PIPESTATUS` as scratch storage.

A standalone executable owns its options, traps, and exit. A sourced library exports functions and clearly documented constants without changing directory, umask, shell flags, traps, or the caller's positional arguments at load time. It returns errors rather than exiting the parent. If supporting both source and execute, guard only the entrypoint and keep initialization side effects out of the sourced path.

Do not assume interactive `.bashrc`, aliases, `CDPATH`, or shopt state. Enable `nullglob`/`globstar` only where needed and define empty-match behavior. `extglob` syntax must be enabled before the containing construct is parsed. For script-relative resources clear `CDPATH` during path resolution and use `BASH_SOURCE[0]` for sourced files; decide whether resources follow the invocation link or resolved installation source.

## Error boundaries

`set -euo pipefail` is a useful executable default, not exception handling. Test functions called inside `if`, `!`, `&&`, or `||` with explicit propagation: their internal commands may not inherit effective errexit behavior. A failing stage followed by a successful log command must not report success. See the [Bash execution environment](https://www.gnu.org/software/bash/manual/html_node/Command-Execution-Environment.html) for subshell behavior.

```bash
publish_report () {
	# Never replace the good report when generation fails, even in an if call.
	local pending="${1}"
	local destination="${2}"
	generate_report > "${pending}" || return "$?"
	mv -- "${pending}" "${destination}" || return "$?"
}
```

The caller owns the pending file and its cleanup; `generate_report` is the target's operation, not an external library supplied by this skill.

Capture a failing status inside `else`, or immediately with `status=0; command || status=$?`. Do not inspect `$?` after another command, and do not capture the original status after `! command` has inverted it. Use `if command; then ...; else ...; fi` when both branches matter.

Handle expected nonzero results explicitly: no regex match, an unavailable optional capability, EOF, or a cancelled selection need not be fatal. Preserve the distinction from invalid regex, unreadable input, or a failed child. Do not blanket-suppress both cases with `|| true`.

For numeric inputs validate syntax, range, and whether zero is meaningful before arithmetic. Avoid octal interpretation of leading-zero decimal input by normalizing deliberately. In strict mode `((count++))` returns failure when its old value is zero; use `count=$((count + 1))` for bookkeeping.

Command substitution strips trailing newlines and normally clears errexit in its subshell. `inherit_errexit` changes part of that behavior, not conditional-function rules. Do not rely on a pipeline's `pipefail` to report a producer hidden in process substitution. If producer success matters, capture to a checked temporary file or manage a child PID/status explicitly.

## Review example

For a retry helper used as `if retry_operation ...`, the helper must inspect every attempt itself and return the final failing status. Test it with an operation that fails before a later successful print; that catches success masking which an ordinary `false` fixture alone can miss.
