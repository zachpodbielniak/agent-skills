#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Validate skill discovery and bundle structure without executing bundled code.
set -euo pipefail

repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
usage () {
	# Keep single-bundle validation available to skill authors outside Make.
	cat <<'HELP'
Usage: bash scripts/validate-skills.sh [SKILL_DIRECTORY ...]
       bash scripts/validate-skills.sh --help|--license
Examples:
  make validate-skills
  bash scripts/validate-skills.sh skills/skill-skill-writer
Requires: Bash 5+, GNU awk/coreutils, Mike Farah yq v4.
Errors fail validation; size recommendations produce advisory warnings.
HELP
}
case "${1:-}" in
	-h|--help) usage; exit 0 ;;
	--license) cat "${repo_dir}/LICENSE"; exit 0 ;;
esac
command -v yq >/dev/null || { printf 'Required: Mike Farah yq v4 (Fedora: yq).\n' >&2; exit 1; }
[[ $(yq --version) == *mikefarah/yq* ]] || { printf 'Required: Mike Farah yq v4.\n' >&2; exit 1; }

errors=0
warnings=0
count=0
error () {
	printf 'ERROR: %s\n' "$*" >&2
	errors=$((errors + 1))
}
warn () {
	printf 'WARN: %s\n' "$*" >&2
	warnings=$((warnings + 1))
}
if [[ $# -eq 0 ]]
then
	set -- "${repo_dir}"/skills/*/
fi
shopt -s nullglob globstar
for dir in "$@"
do
	dir="${dir%/}"
	name="${dir##*/}"
	entry="${dir}/SKILL.md"
	count=$((count + 1))
	[[ $name =~ ^skill-[a-z0-9]+(-[a-z0-9]+)*$ ]] || error "${dir}: invalid skill directory name"
	if [[ ! -f $entry ]]
	then
		error "${entry}: missing uppercase SKILL.md"
		continue
	fi
	# Extract only discovery metadata; YAML-looking examples in the body are unrelated.
	if ! metadata="$(awk 'NR == 1 { if ($0 != "---") exit 1; next } /^---$/ { closed = 1; exit } { print } END { if (!closed) exit 1 }' "$entry")"
	then
		error "${entry}: missing frontmatter delimiters on separate lines"
		continue
	fi
	if ! printf '%s\n' "$metadata" | yq -e 'tag == "!!map" and (.name | tag == "!!str") and (.description | tag == "!!str") and (.name | test("^[a-z0-9]+(-[a-z0-9]+)*$")) and (.description | test("[^[:space:]]"))' >/dev/null 2>&1
	then
		error "${entry}: invalid YAML or missing/non-string name or description"
		continue
	fi
	actual_name="$(printf '%s\n' "$metadata" | yq -r '.name')"
	[[ $actual_name == "$name" ]] || error "${entry}: metadata name does not match directory"
	description="$(printf '%s\n' "$metadata" | yq -r '.description')"
	[[ ${#description} -lt 200 ]] || warn "${entry}: description is ${#description} characters (recommend under 200)"

	# Ignore fenced examples so scaffold headings cannot satisfy missing real sections.
	headings="$(awk '
		/^ *(```+|~~~+)/ {
			match($0, /^ *(```+|~~~+)/, marker)
			if (!fence) { fence = substr(marker[1], 1, 1); width = length(marker[1]) }
			else if (substr(marker[1], 1, 1) == fence && length(marker[1]) >= width && $0 ~ /^ *(```+|~~~+) *$/) fence = ""
			next
		}
		!fence && /^#{1,2} / { print }
	' "$entry")"
	[[ $headings == '# '* ]] || error "${entry}: missing title"
	for section in 'When to Use' Instructions 'Output Format' Examples
	do
		if ! printf '%s\n' "$headings" | awk -v required="## ${section}" '$0 == required { found = 1 } END { exit !found }'
		then
			error "${entry}: missing ${section} section outside fenced examples"
		fi
	done

	for resource in "$dir"/*
	do
		[[ -d $resource ]] || continue
		case "${resource##*/}" in
			references|scripts|templates|assets|agents) ;;
			*) error "${resource}: unsupported resource directory" ;;
		esac
	done
	for file in "$dir"/**/*
	do
		[[ -f $file ]] || continue
		limit=0
		case "$file" in
			*/SKILL.md) limit=500 ;;
			*/references/*)
				limit=200
				[[ ${file##*/} =~ ^[a-z0-9]+(-[a-z0-9]+)*\.md$ ]] || error "${file}: references must be lowercase kebab-case Markdown"
				;;
		*/scripts/*)
			limit=300
			[[ ${file##*/} =~ ^[a-z0-9]+([.-][a-z0-9]+)+$ ]] || error "${file}: script name must be lowercase with an extension"
			;;
			*/templates/*)
				limit=100
				[[ ${file##*/} =~ ^[a-z0-9]+([.-][a-z0-9]+)+\.template$ ]] || error "${file}: template name must include its target extension"
				;;
		esac
		lines="$(wc -l < "$file")"
		if [[ $limit -gt 0 && $lines -gt $limit ]]
		then
			warn "${file}: ${lines} lines (recommend at most ${limit}; document justified exceptions)"
		fi
		[[ $file == *.md ]] || continue
		# Check literal relative Markdown file links, excluding code, web URLs and anchors.
		while IFS= read -r target
		do
			case "$target" in
				*://*|mailto:*|\#*|/*) continue ;;
			esac
			target="${target%%#*}"
			[[ -z $target || -e "${file%/*}/${target}" ]] || error "${file}: broken relative link ${target}"
		done < <(awk '
			/^ *(```+|~~~+)/ {
				match($0, /^ *(```+|~~~+)/, marker)
				if (!fence) { fence = substr(marker[1], 1, 1); width = length(marker[1]) }
				else if (substr(marker[1], 1, 1) == fence && length(marker[1]) >= width && $0 ~ /^ *(```+|~~~+) *$/) fence = ""
				next
			}
			!fence {
				line = $0
				while (match(line, /\]\(([^)]+)\)/, link)) {
					print link[1]
					line = substr(line, RSTART + RLENGTH)
				}
			}
		' "$file")
	done
done
[[ $count -gt 0 ]] || error 'No skills found'
if [[ $errors -gt 0 ]]
then
	printf 'Skill structure failed: %s skills, %s errors, %s warnings.\n' "$count" "$errors" "$warnings" >&2
	exit 1
fi
printf 'Skill structure passed: %s skills, %s advisory warnings.\n' "$count" "$warnings"
