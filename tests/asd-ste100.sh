#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Execute the bundled STE linter against fixtures for findings, skips and failures.
set -euo pipefail
case "${1:-}" in
	-h|--help)
		printf '%s\n' 'Usage: bash tests/asd-ste100.sh [--help|--license]' \
			'Examples: make tests-asd-ste100; bash tests/asd-ste100.sh' \
			'Requires: bash, gawk, coreutils, grep, ShellCheck.'
		exit 0 ;;
	--license) printf '%s\n' 'AGPL-3.0-or-later'; exit 0 ;;
	'') ;;
	*) printf 'Unknown argument: %s\n' "${1}" >&2; exit 2 ;;
esac
[[ $# -le 1 ]] || exit 2
repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
lint="${repo_dir}/skills/skill-asd-ste100/scripts/ste-lint.sh"
bash -n "${lint}"
shellcheck "${lint}"
fixture_dir="$(mktemp -d)"
cleanup () {
	# Only the fixture files this harness creates are removed.
	local file
	for file in input.md input.org clean.md actual errors
	do
		if [[ -f "${fixture_dir}/${file}" ]]
		then
			unlink "${fixture_dir}/${file}"
		fi
	done
	rmdir "${fixture_dir}"
}
trap cleanup EXIT

run_lint () {
	# Capture output and the exit status without tripping errexit.
	local status=0
	bash "${lint}" "$@" > "${fixture_dir}/actual" 2> "${fixture_dir}/errors" || status=$?
	printf '%s' "${status}"
}

expect_line () {
	# Each expected finding must appear as one exact output record.
	grep -Fqx -- "${1}" "${fixture_dir}/actual" || {
		printf 'Missing finding: %s\nActual output:\n' "${1}" >&2
		cat "${fixture_dir}/actual" >&2
		exit 1
	}
}

# Metadata works without input.
[[ "$(run_lint --help < /dev/null)" -eq 0 && -s "${fixture_dir}/actual" ]]
[[ "$(run_lint --license < /dev/null)" -eq 0 && -s "${fixture_dir}/actual" ]]

# Markdown: findings keep their line numbers; headings and code blocks are skipped.
cat > "${fixture_dir}/input.md" <<'TEXT'
# Utilize the heading

In order to ensure that the agent is configured, verify that the endpoint has been set prior to restarting the application.

- Don't utilize `perform_thing()` here, e.g. in the shell.

```sh
ensure utilize verify
```
TEXT
in="${fixture_dir}/input.md"
[[ "$(run_lint --mode procedural "${in}")" -eq 1 ]]
expect_line "${in}:3: [unapproved-word] 'in order to' -> TO"
expect_line "${in}:3: [unapproved-word] 'prior to' -> BEFORE"
expect_line "${in}:3: [unapproved-word] 'ensure' -> MAKE SURE"
expect_line "${in}:3: [unapproved-word] 'verify' -> MAKE SURE"
expect_line "${in}:3: [passive-voice] 'is configured': write an active command"
expect_line "${in}:3: [verb-tense] 'has been': use the simple past or present"
expect_line "${in}:3: [passive-voice] 'been set': write an active command"
expect_line "${in}:3: [ing-form] 'restarting': use an approved verb form unless it is a technical name"
expect_line "${in}:3: [sentence-length] 21 words (maximum 20 for procedural text)"
expect_line "${in}:5: [contraction] 'don't': write the full words"
expect_line "${in}:5: [unapproved-word] 'utilize' -> USE"
[[ "$(wc -l < "${fixture_dir}/actual")" -eq 11 ]]

# The descriptive limit is 25 words, and --allow suppresses a technical name.
[[ "$(run_lint --allow restarting "${in}")" -eq 1 ]]
if grep -q 'sentence-length\|ing-form' "${fixture_dir}/actual"
then
	printf '%s\n' 'Allowed word or descriptive limit was not applied.' >&2
	exit 1
fi

# Org: headings, keywords, drawers and src blocks are skipped; verbatim is one word.
printf '%s\n' '* Utilize heading' ':PROPERTIES:' '#+begin_src sh' 'ensure' '#+end_src' \
	'Use =ensure_it= to rotate the log.' > "${fixture_dir}/input.org"
in="${fixture_dir}/input.org"
[[ "$(run_lint "${in}")" -eq 1 ]]
expect_line "${in}:6: [unapproved-word] 'rotate' -> TURN"
[[ "$(wc -l < "${fixture_dir}/actual")" -eq 1 ]]

# Paragraph length counts sentences in descriptive mode only.
for count in 1 2 3 4 5 6 7
do
	printf 'The pump is %s. ' "${count}"
done > "${fixture_dir}/clean.md"
[[ "$(run_lint "${fixture_dir}/clean.md")" -eq 1 ]]
expect_line "${fixture_dir}/clean.md:1: [paragraph-length] 7 sentences (maximum 6)"
[[ "$(run_lint --mode procedural "${fixture_dir}/clean.md")" -eq 0 ]]

# Clean STE text from stdin has no findings.
printf '%s\n' '1. Stop the application.' '2. If the agent does not start, do a check of the log.' > "${fixture_dir}/clean.md"
[[ "$(run_lint --mode procedural < "${fixture_dir}/clean.md")" -eq 0 && ! -s "${fixture_dir}/actual" ]]

# Usage and input errors exit 2 with a diagnostic and no findings.
expect_failure () {
	[[ "$(run_lint "$@" < /dev/null)" -eq 2 ]]
	[[ ! -s "${fixture_dir}/actual" && -s "${fixture_dir}/errors" ]]
}
expect_failure --unknown
expect_failure --mode
expect_failure --mode sideways
expect_failure --max-words 0
expect_failure --format docx
expect_failure --map "${fixture_dir}/missing.csv"
expect_failure "${fixture_dir}/missing.md"
expect_failure "${fixture_dir}"
printf '%s\n' 'ASD-STE100 linter contracts passed.'
