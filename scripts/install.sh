#!/usr/bin/env bash
# Install independent copies and narrowly scoped compatibility links.
set -euo pipefail
shopt -s nullglob

repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
shared_dir="${AGENTS_HOME:-${HOME}/.agents}"
claude_dir="${CLAUDE_DIR:-${HOME}/.claude}"
grok_dir="${GROK_DIR:-${HOME}/.grok}"
opencode_dir="${OPENCODE_DIR:-${HOME}/.config/opencode}"
state_dir="${shared_dir}/.agent-skills-state"
legacy_dir="${repo_dir}"
if git_dir="$(git -C "${repo_dir}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"
then
	legacy_dir="$(dirname -- "${git_dir}")"
fi

usage () {
	# Keep the helper usable without Make and document its constrained interface.
	cat <<'HELP'
Usage: install.sh <install|uninstall|list> [all|skills|agents] [all|claude|grok|opencode]
       install.sh -h|--help|--license
Examples:
  bash scripts/install.sh install all all
  AGENTS_HOME=/tmp/shared bash scripts/install.sh install skills claude
Environment: AGENTS_HOME, CLAUDE_DIR, GROK_DIR, OPENCODE_DIR (default under HOME).
HELP
}

archive_entry () {
	# Move collisions outside discovery roots; never follow or erase their links.
	local entry="${1}" backup_dir
	if [[ -e "${entry}" || -L "${entry}" ]]
	then
		mkdir -p -- "${shared_dir}/.agent-skills-backups"
		backup_dir="$(mktemp -d "${shared_dir}/.agent-skills-backups/entry.XXXXXXXX")"
		mv -T -- "${entry}" "${backup_dir}/$(basename -- "${entry}")"
		printf 'Archived %s in %s\n' "${entry}" "${backup_dir}"
	fi
}

matches_link () {
	# Compare normalized paths, including dangling links left by old checkouts.
	local entry="${1}" target="${2}"
	[[ -L "${entry}" && "$(readlink -m -- "${entry}")" == "$(realpath -m -- "${target}")" ]]
}

remove_link () {
	# Only unlink an exact known target; unrelated user entries stay untouched.
	local entry="${1}" target="${2}"
	if matches_link "${entry}" "${target}"
	then
		unlink -- "${entry}"
	fi
}

install_link () {
	# Preserve collisions, including directories, before publishing a single link.
	local entry="${1}" target="${2}"
	# A tool's entire skills/agents directory may already alias the shared directory.
	if [[ ! -L "${entry}" && "$(realpath -m -- "${entry}")" == "$(realpath -m -- "${target}")" ]]
	then
		return
	fi
	if matches_link "${entry}" "${target}"
	then
		return
	fi
	mkdir -p -- "$(dirname -- "${entry}")"
	archive_entry "${entry}"
	ln -sT -- "${target}" "${entry}"
}

process_entry () {
	# Copy the entire skill bundle, but expose agents as the Markdown files tools read.
	local category="${1}" source="${2}" name="${3}"
	local destination="${shared_dir}/${category}/${name}"
	local marker="${state_dir}/${category}/${name}"
	local link old_source root
	local -a links=() old_links=()
	if [[ "${category}" == skills ]]
	then
		[[ "${tool}" != all && "${tool}" != claude ]] || links+=("${claude_dir}/skills/${name}")
		[[ "${tool}" != all && "${tool}" != grok ]] || links+=("${grok_dir}/skills/${name}")
		[[ "${tool}" != all && "${tool}" != claude ]] || old_links+=("${claude_dir}/commands/${name}.md")
		[[ "${tool}" != all && "${tool}" != opencode ]] || old_links+=("${opencode_dir}/skills/${name}/SKILL.md")
		old_source="skills/${name}/SKILL.md"
	else
		[[ "${tool}" != all && "${tool}" != claude ]] || links+=("${claude_dir}/agents/${name}")
		[[ "${tool}" != all && "${tool}" != grok ]] || links+=("${grok_dir}/agents/${name}")
		[[ "${tool}" != all && "${tool}" != opencode ]] || links+=("${opencode_dir}/agents/${name}")
		old_source="agents/${name%.md}/agent.md"
	fi

	if [[ "${action}" == list ]]
	then
		if [[ -e "${destination}" || -L "${destination}" ]]
		then
			printf '%s\n' "${destination}"
		fi
		for link in "${links[@]}"
		do
			if [[ -L "${link}" ]]
			then
				printf '  %s -> %s\n' "${link}" "$(readlink -- "${link}")"
			fi
		done
		return
	fi

	if [[ "${action}" == install ]]
	then
		mkdir -p -- "${shared_dir}/${category}" "${state_dir}/${category}"
		# Staging with dereferencing makes even bundled symlinks independent of the repo.
		local stage
		stage="$(mktemp -d "${shared_dir}/.agent-skills-stage.XXXXXXXX")"
		if ! cp -aL -- "${source}" "${stage}/${name}"
		then
			archive_entry "${stage}"
			return 1
		fi
		archive_entry "${destination}"
		mv -T -- "${stage}/${name}" "${destination}"
		rmdir -- "${stage}"
		: > "${marker}"
		for link in "${links[@]}"
		do
			install_link "${link}" "${destination}"
		done
		printf 'Installed %s\n' "${destination}"
	else
		for link in "${links[@]}"
		do
			remove_link "${link}" "${destination}"
			for root in "${repo_dir}" "${legacy_dir}"
			do
				remove_link "${link}" "${root}/${old_source}"
			done
		done
		if [[ -f "${marker}" ]]
		then
			archive_entry "${destination}"
			unlink -- "${marker}"
		fi
	fi
	# Retire the old command and per-file skill links only when this repo owns them.
	for link in "${old_links[@]}"
	do
		for root in "${repo_dir}" "${legacy_dir}"
		do
			remove_link "${link}" "${root}/${old_source}"
		done
	done
}

case "${1:-}" in
	-h|--help) usage; exit 0 ;;
	--license) cat "${repo_dir}/LICENSE"; exit 0 ;;
esac
action="${1:-}"
selection="${2:-all}"
tool="${3:-all}"
if [[ $# -gt 3 || ! "${action}" =~ ^(install|uninstall|list)$ || ! "${selection}" =~ ^(all|skills|agents)$ || ! "${tool}" =~ ^(all|claude|grok|opencode)$ ]]
then
	usage >&2
	exit 2
fi
# Resolve overrides once so links remain absolute when installed via relative paths.
shared_dir="$(realpath -m -- "${shared_dir}")"
state_dir="${shared_dir}/.agent-skills-state"
if [[ "${action}" != list ]]
then
	# Refuse parent aliases into the checkout before any writes can touch source files.
	for parent in "${shared_dir}" "${shared_dir}/skills" "${shared_dir}/agents" \
		"${state_dir}" "${state_dir}/skills" "${state_dir}/agents" "${shared_dir}/.agent-skills-backups" \
		"${claude_dir}/skills" "${claude_dir}/commands" "${claude_dir}/agents" \
		"${grok_dir}/skills" "${grok_dir}/agents" "${opencode_dir}/skills" "${opencode_dir}/agents"
	do
		resolved="$(realpath -m -- "${parent}")"
		for root in "${repo_dir}" "${legacy_dir}"
		do
			if [[ "${resolved}" == "${root}" || "${resolved}" == "${root}/"* ]]
			then
				printf 'Refusing destination parent inside the repository: %s\n' "${parent}" >&2
				exit 1
			fi
		done
	done
fi
if [[ "${selection}" != agents ]]
then
	for source in "${repo_dir}"/skills/*/SKILL.md
	do
		bundle="$(dirname -- "${source}")"
		process_entry skills "${bundle}" "$(basename -- "${bundle}")"
	done
	# Publish the replacement first, then retire only copies tracked by this installer.
	# Removed source directories cannot otherwise be discovered during reinstall.
	if [[ "${action}" == install && -f "${repo_dir}/skills/skill-c-project/SKILL.md" ]]
	then
		for retired in skill-new-c-project skill-gobject-type skill-gobject-interface \
			skill-gtest-scaffold skill-makefile-template skill-mcp-server
		do
			if [[ -f "${state_dir}/skills/${retired}" ]]
			then
				action=uninstall
				selected_tool="${tool}"
				tool=all
				process_entry skills "${repo_dir}/skills/${retired}" "${retired}"
				tool="${selected_tool}"
				action=install
			elif [[ -e "${shared_dir}/skills/${retired}" || -L "${shared_dir}/skills/${retired}" ]]
			then
				printf 'Unmanaged retired skill remains discoverable; preserved: %s\n' "${shared_dir}/skills/${retired}" >&2
			fi
		done
	fi
fi
if [[ "${selection}" != skills ]]
then
	for source in "${repo_dir}"/agents/*/agent.md
	do
		bundle="$(dirname -- "${source}")"
		process_entry agents "${source}" "$(basename -- "${bundle}").md"
	done
fi
