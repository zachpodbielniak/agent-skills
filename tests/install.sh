#!/usr/bin/env bash
# Exercise real Make targets against a disposable repo and home, never user config.
set -euo pipefail
scratch="$(mktemp -d)"
trap 'rm -rf -- "${scratch}"' EXIT
repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
fixture="${scratch}/repo with spaces"
test_home="${scratch}/home with spaces"
mkdir -p "${fixture}" "${test_home}"
cp -a "${repo_dir}/Makefile" "${repo_dir}/scripts" "${repo_dir}/LICENSE" "${fixture}/"
mkdir -p "${fixture}/skills/skill-example/resources" "${fixture}/agents/agent-example"
printf 'original\n' > "${fixture}/skills/skill-example/SKILL.md"
printf 'resource\n' > "${fixture}/skills/skill-example/resources/example.txt"
ln -s resources/example.txt "${fixture}/skills/skill-example/reference.txt"
printf 'agent\n' > "${fixture}/agents/agent-example/agent.md"

run_make () {
	# Override all exported Make paths to isolate tests even under `make tests`.
	make --no-print-directory -s -C "${fixture}" "HOME=${test_home}" \
		"AGENTS_HOME=${test_home}/.agents" "CLAUDE_DIR=${test_home}/.claude" \
		"GROK_DIR=${test_home}/.grok" "OPENCODE_DIR=${test_home}/.config/opencode" "${@}"
}

# Seed a legacy install, an unrelated command, and a central repo symlink.
mkdir -p "${test_home}/.claude/commands" "${test_home}/.config/opencode/skills/skill-example" "${test_home}/.agents/skills"
ln -s "${fixture}/skills/skill-example/SKILL.md" "${test_home}/.claude/commands/skill-example.md"
ln -s "${fixture}/skills/skill-example/SKILL.md" "${test_home}/.config/opencode/skills/skill-example/SKILL.md"
printf 'mine\n' > "${test_home}/.claude/commands/personal.md"
ln -s "${fixture}/skills/skill-example" "${test_home}/.agents/skills/skill-example"
run_make install > "${scratch}/install.log"
central="${test_home}/.agents/skills/skill-example"
[[ -d "${central}" && ! -L "${central}" && ! -L "${central}/reference.txt" ]]
cmp "${fixture}/skills/skill-example/resources/example.txt" "${central}/reference.txt"
[[ ! -e "${test_home}/.claude/commands/skill-example.md" && ! -L "${test_home}/.claude/commands/skill-example.md" ]]
[[ ! -L "${test_home}/.config/opencode/skills/skill-example/SKILL.md" ]]
for config in .claude .grok
do
	[[ "$(readlink "${test_home}/${config}/skills/skill-example")" == "${central}" ]]
	[[ "$(readlink "${test_home}/${config}/agents/agent-example.md")" == "${test_home}/.agents/agents/agent-example.md" ]]
done
[[ -L "${test_home}/.config/opencode/agents/agent-example.md" ]]
[[ ! -L "${test_home}/.agents/agents/agent-example.md" ]]

# Copies survive source changes; reinstall replaces whole bundles and preserves collisions.
printf 'changed\n' > "${fixture}/skills/skill-example/SKILL.md"
[[ "$(cat "${central}/SKILL.md")" == original ]]
printf 'stale\n' > "${central}/stale.txt"
unlink "${test_home}/.grok/skills/skill-example"
mkdir -p "${test_home}/.grok/skills/skill-example"
printf 'personal content\n' > "${test_home}/.grok/skills/skill-example/personal.txt"
run_make install > "${scratch}/reinstall.log"
[[ ! -e "${central}/stale.txt" && "$(cat "${central}/SKILL.md")" == changed ]]
[[ -n "$(find "${test_home}/.agents/.agent-skills-backups" -name personal.txt -print -quit)" ]]
run_make list > "${scratch}/list.log"
rg -q '\.agents/skills/skill-example' "${scratch}/list.log"

# Uninstall removes owned links, archives edited copies, and leaves foreign entries alone.
printf 'local edit\n' > "${central}/SKILL.md"
unlink "${test_home}/.grok/agents/agent-example.md"
ln -s /unrelated/agent.md "${test_home}/.grok/agents/agent-example.md"
run_make uninstall > "${scratch}/uninstall.log"
[[ ! -e "${central}" && ! -L "${test_home}/.claude/skills/skill-example" ]]
[[ "$(readlink "${test_home}/.grok/agents/agent-example.md")" == /unrelated/agent.md ]]
[[ "$(cat "${test_home}/.claude/commands/personal.md")" == mine ]]
[[ "$(cat "${fixture}/skills/skill-example/SKILL.md")" == changed ]]
run_make uninstall > /dev/null

# Selected installs still copy centrally but create only the requested links.
run_make install-opencode > /dev/null
[[ -d "${central}" && ! -L "${test_home}/.claude/skills/skill-example" ]]
[[ -L "${test_home}/.config/opencode/agents/agent-example.md" ]]
run_make uninstall > /dev/null
run_make install-skills > /dev/null
[[ ! -e "${test_home}/.agents/agents/agent-example.md" ]]
run_make uninstall-skills > /dev/null
run_make install-agents > /dev/null
[[ ! -e "${central}" ]]
run_make uninstall-agents > /dev/null
# Whole-directory aliases to shared storage must not replace the shared copies with links.
mv "${test_home}/.claude/skills" "${test_home}/old-claude-skills"
ln -s "${test_home}/.agents/skills" "${test_home}/.claude/skills"
run_make install-skills > /dev/null
[[ -d "${central}" && ! -L "${central}" ]]
run_make uninstall-skills > /dev/null
# A parent alias into source is rejected before copying or modifying any source file.
mv "${test_home}/.agents/skills" "${test_home}/old-shared-skills"
ln -s "${fixture}/skills" "${test_home}/.agents/skills"
if run_make install-skills > /dev/null 2>&1
then
	exit 1
fi
[[ "$(cat "${fixture}/skills/skill-example/SKILL.md")" == changed ]]
bash "${fixture}/scripts/install.sh" --help > /dev/null
bash "${fixture}/scripts/install.sh" --license > /dev/null
if bash "${fixture}/scripts/install.sh" nonsense > /dev/null 2>&1
then
	exit 1
fi
printf 'Installation tests passed.\n'
