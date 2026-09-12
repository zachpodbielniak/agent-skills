# Streams, filenames, and structured data

Read for line transformations, path lists, command execution, YAML/configuration, or data serialization.

## Keep representation explicit

Use arrays for argv and lists of shell values: `"${items[@]}"` means separate arguments, while `"${items[*]}"` is a joined presentation string. Never iterate `for file in $(...)` or parse `ls` to obtain arbitrary filenames. Add `--` to external utilities where they support it; otherwise resolve option-looking paths deliberately.

For text lines preserve backslashes/whitespace with `IFS= read -r`. Decide what to do with an unterminated final line:

```bash
# A nonempty final record is processed once; empty input emits no records.
while IFS= read -r line || [[ -n "${line}" ]]
do
	printf '%s\n' "${line}"
done
```

That example normalizes a final record to newline termination. Byte-preserving tools need a different contract. Shell variables cannot hold NUL bytes, and `$(cat)` drops trailing newlines; stream directly through a suitable tool when exact bytes matter. Avoid buffering a whole log just to apply a line operation. Prefer one `awk`/`sed` invocation to one subprocess per line when appropriate.

Use NUL-delimited paths end to end for arbitrary filenames (`find -print0`, `read -r -d ''`, `xargs -0`, or compatible GNU Parallel input). Newline lists are acceptable only under an explicit filename restriction. A line-oriented editor rename UI must refuse unrepresentable names, validate all destination collisions, and preserve a reviewed mapping before applying changes.

## Data is not executable syntax

Use `printf '%s\n' "${value}"`, never a user-controlled format string. Treat escape interpretation as an explicit opt-in feature. Keep a literal pattern distinct from a regex and report invalid regex separately from no match. Pass values through tool arguments/environment rather than interpolating them into an awk program, yq expression, or shell command.

Reserve `bash -c` for a command whose contract intentionally accepts trusted shell source, such as a shell-expression runner. An argv wrapper does not need it. If shell source is intentional, document that boundary and use positional arguments for unrelated data. `%q` can serialize an argument for Bash specifically; it is not quoting for YAML, SQL, another shell, or an arbitrary editor command. Never `eval` an untrusted `.env` or config file.

For YAML use the project's parser, normally Mike Farah `yq` v4, and verify that implementation before relying on its syntax. Parse the whole document, then validate node kinds and required fields. Successful parsing or empty output does not prove a requested list exists or is a sequence. Distinguish absent, null, false, zero, empty string, and malformed nodes according to the schema. Inject user keys/values using the parser's data mechanisms rather than executable query interpolation.

Serialize YAML/JSON with a real serializer; do not build quoted strings with `echo` and substitutions. A narrowly controlled generated flat metadata format can have a documented restricted reader, but that does not justify using regex as a general JSON/YAML parser.

## Example and checks

A line-prefix filter keeps a prefix containing spaces, backslashes, glob characters, and shell punctuation literal. Test empty input, blank records, Unicode, CRLF policy, and the last record without a newline. A path-processing command additionally tests a leading dash and embedded newline using NUL fixtures. For a YAML list loader, test an absent optional key, an empty list, a scalar where a list belongs, and invalid syntax.
