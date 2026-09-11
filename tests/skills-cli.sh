#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Verify the real skills CLI against every bundle without touching user skills.
set -euo pipefail

repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
case "${1:-}" in
	-h|--help)
		printf 'Usage: bash tests/skills-cli.sh [--help|--license]\n\nExamples:\n  make tests-skills-cli\n  make tests-skills-cli SKILLS_CLI_VERSION=latest\n'
		exit 0
		;;
	--license)
		cat "${repo_dir}/LICENSE"
		exit 0
		;;
	'') ;;
	*) printf 'Unknown argument: %s\n' "$1" >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { printf 'Too many arguments\n' >&2; exit 1; }

scratch="$(mktemp -d)"
trap 'rm -rf -- "${scratch}"' EXIT
trap 'printf "Skills CLI test failed at line %s\n" "${LINENO}" >&2' ERR
mkdir -p "${scratch}/project with spaces"
cd -- "${scratch}/project with spaces"
export DISABLE_TELEMETRY=1
cli_package="skills@${SKILLS_CLI_VERSION:-1.5.25}"

# Listing exercises upstream YAML parsing; installation catches silently skipped skills.
npx --yes "${cli_package}" add "${repo_dir}" --list
npx --yes "${cli_package}" add "${repo_dir}" --skill '*' --agent opencode --yes
shopt -s nullglob
source_skills=("${repo_dir}"/skills/*/SKILL.md)
installed_skills=(.agents/skills/*/SKILL.md)
[[ ${#source_skills[@]} -gt 0 ]]
[[ ${#source_skills[@]} -eq ${#installed_skills[@]} ]]

# Compare complete directories so references and other bundled assets cannot go missing.
for skill_file in "${source_skills[@]}"
do
	skill_dir="${skill_file%/SKILL.md}"
	skill_name="${skill_dir##*/}"
	diff -r -- "${skill_dir}" ".agents/skills/${skill_name}"
done
[[ ! -e .agents/agents ]]
printf 'Skills CLI installation passed for %s complete bundles.\n' "${#source_skills[@]}"
