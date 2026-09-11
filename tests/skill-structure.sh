#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Use valid and malformed bundles to verify the public validation command.
set -euo pipefail
repo_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
case "${1:-}" in
	-h|--help)
		printf 'Usage: bash tests/skill-structure.sh [--help|--license]\nExamples:\n  make tests\n  bash tests/skill-structure.sh\n'
		exit 0 ;;
	--license) cat "${repo_dir}/LICENSE"; exit 0 ;;
	'') ;;
	*) printf 'Unknown argument: %s\n' "$1" >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { printf 'Too many arguments\n' >&2; exit 1; }
scratch="$(mktemp -d)"
trap 'rm -rf -- "${scratch}"' EXIT
fixture="${scratch}/path with spaces/skill-example"
mkdir -p "$fixture/references"
cat > "${scratch}/valid.md" <<'SKILL'
---
name: skill-example
description: >
  Inspect staged changes when asked for a commit message.
---
# Example

Describe the staged change.

## When to Use
When asked for a commit message.

## Instructions
Read [the conventions](references/conventions.md) when choosing a prefix.

## Output Format
One conventional commit subject.

## Examples
Input: a parser fix. Output: `fix: accept empty input`.
SKILL
printf '# Conventions\n\nUse fix for bug fixes.\n' > "$fixture/references/conventions.md"
cp "${scratch}/valid.md" "$fixture/SKILL.md"
bash "${repo_dir}/scripts/validate-skills.sh" "$fixture" > "${scratch}/result" 2>&1

reject () {
	# Match the reason as well as the failure, so missing dependencies cannot pass.
	local expected="$1"
	if bash "${repo_dir}/scripts/validate-skills.sh" "$fixture" > "${scratch}/result" 2>&1
	then
		printf 'Validator incorrectly accepted fixture: %s\n' "$expected" >&2
		exit 1
	fi
	if ! rg -F -- "$expected" "${scratch}/result" >/dev/null
	then
		cat "${scratch}/result" >&2
		exit 1
	fi
	cp "${scratch}/valid.md" "$fixture/SKILL.md"
}

sed -i '1d' "$fixture/SKILL.md"
reject 'missing frontmatter delimiters'
sed -i 's/name: skill-example/name: skill-other/' "$fixture/SKILL.md"
reject 'metadata name does not match directory'
sed -i '/^name:/d' "$fixture/SKILL.md"
reject 'invalid YAML or missing/non-string'
sed -i '/^description:/,+1c\description: []' "$fixture/SKILL.md"
reject 'invalid YAML or missing/non-string'
sed -i '/^description:/,+1c\description: "   "' "$fixture/SKILL.md"
reject 'invalid YAML or missing/non-string'
sed -i '/^description:/,+1c\description: [unterminated' "$fixture/SKILL.md"
reject 'invalid YAML or missing/non-string'
sed -i 's@references/conventions.md@references/missing.md@' "$fixture/SKILL.md"
reject 'broken relative link'
sed -i '/^## Examples$/,$d' "$fixture/SKILL.md"
cat >> "$fixture/SKILL.md" <<'FENCE'
````markdown
## Examples
```bash
printf 'A scaffold example must not satisfy the real Examples section.\n'
```
````
FENCE
reject 'missing Examples section'
mv "$fixture/SKILL.md" "$fixture/skill.md"
reject 'missing uppercase SKILL.md'
unlink "$fixture/skill.md"
printf 'Not documentation\n' > "$fixture/references/helper.sh"
reject 'references must be lowercase kebab-case Markdown'
unlink "$fixture/references/helper.sh"
mkdir "$fixture/unexpected"
reject 'unsupported resource directory'
rmdir "$fixture/unexpected"

# Recommendations remain advisory: intact templates must not fail a valid bundle.
mkdir "$fixture/templates"
awk 'BEGIN { for (i = 0; i < 101; i++) print "/* template content */" }' > "$fixture/templates/example.c.template"
bash "${repo_dir}/scripts/validate-skills.sh" "$fixture" > "${scratch}/result" 2>&1
rg -F 'recommend at most 100' "${scratch}/result" >/dev/null
printf 'Skill structure regression checks passed.\n'
