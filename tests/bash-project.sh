#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Execute the bundled filter to check data boundaries and parser failures.
set -euo pipefail
case "${1:-}" in
	-h|--help)
		printf '%s\n' 'Usage: bash tests/bash-project.sh [--help|--license]' \
			'Examples: make tests-bash-project; bash tests/bash-project.sh' \
			'Requires: bash, coreutils, diffutils, ShellCheck.'
		exit 0 ;;
	--license) printf '%s\n' 'AGPL-3.0-or-later'; exit 0 ;;
	'') ;;
	*) printf 'Unknown argument: %s\n' "${1}" >&2; exit 2 ;;
esac
[[ $# -le 1 ]] || exit 2
repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
template="${repo_dir}/skills/skill-bash-project/templates/line-prefix.sh.template"
bash -n "${template}"
shellcheck "${template}"
fixture_dir="$(mktemp -d)"
cleanup () {
	# Only the fixture files this harness creates are removed.
	local file
	for file in input expected actual errors marker '-input file'
	do
		if [[ -f "${fixture_dir}/${file}" ]]
		then
			unlink "${fixture_dir}/${file}"
		fi
	done
	rmdir "${fixture_dir}"
}
trap cleanup EXIT

# Metadata works without input, and literal text is never executed or expanded.
bash "${template}" --help < /dev/null > "${fixture_dir}/actual"
[[ -s "${fixture_dir}/actual" ]]
bash "${template}" --license < /dev/null > "${fixture_dir}/actual"
[[ -s "${fixture_dir}/actual" ]]
printf 'one\n\nback\\slash\nété' > "${fixture_dir}/input"
prefix="\$(touch marker) %s * "
printf '%s\n' "${prefix}one" "${prefix}" "${prefix}back\slash" "${prefix}été" > "${fixture_dir}/expected"
(
	cd "${fixture_dir}"
	bash "${template}" --prefix "${prefix}" < input > actual
)
cmp "${fixture_dir}/expected" "${fixture_dir}/actual"

# The parser terminator protects an option-looking filename with spaces.
printf 'record' > "${fixture_dir}/-input file"
(
	cd "${fixture_dir}"
	bash "${template}" --prefix '- ' -- '-input file' > actual
)
printf '%s\n' '- record' > "${fixture_dir}/expected"
cmp "${fixture_dir}/expected" "${fixture_dir}/actual"
[[ ! -e "${fixture_dir}/marker" ]]
bash "${template}" --prefix=x < /dev/null > "${fixture_dir}/actual"
[[ ! -s "${fixture_dir}/actual" ]]
bash "${template}" --prefix= -- "${fixture_dir}/input" > "${fixture_dir}/actual"
printf 'one\n\nback\\slash\nété\n' > "${fixture_dir}/expected"
cmp "${fixture_dir}/expected" "${fixture_dir}/actual"

expect_failure () {
	# Running a separate Bash process preserves the template's own error mode.
	local expected_status="${1}"
	local status=0
	shift
	bash "${template}" "$@" < /dev/null > "${fixture_dir}/actual" 2> "${fixture_dir}/errors" || status=$?
	[[ "${status}" -eq "${expected_status}" ]]
	[[ ! -s "${fixture_dir}/actual" && -s "${fixture_dir}/errors" ]]
}
expect_failure 2 --unknown
expect_failure 2 --prefix
expect_failure 2 -- first second
expect_failure 1 -- "${fixture_dir}/missing"
expect_failure 1 -- "${fixture_dir}"

# A write failure must escape the filter function, rather than look like EOF.
status=0
bash "${template}" < "${fixture_dir}/input" > /dev/full 2> "${fixture_dir}/errors" || status=$?
[[ "${status}" -ne 0 && -s "${fixture_dir}/errors" ]]
printf '%s\n' 'Bash project template contracts passed.'
