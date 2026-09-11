# Skills — Format Specification

A **skill** is a self-contained bundle with a Markdown entrypoint that instructs an AI agent how to perform a specific task. Skills are the building blocks of agent workflows.

## File Location

```
skills/skill-<skill-name>/SKILL.md
```

Directory names use `lowercase-kebab-case` with a `skill-` prefix (e.g., `skill-port-to-crispy`). The file is always named `SKILL.md` (uppercase, compatible with OpenCode).

## Required Sections

Every skill file must include these sections:

### 0. YAML Frontmatter

```markdown
---
name: skill-<skill-name>
description: >
  Brief description of what this skill does and when to trigger it.
  Used by tools like Claude Code for command discovery and matching.
---
```

The `name` field must match the directory name. The `description` field should include trigger keywords — phrases or terms that help the tool decide when this skill is relevant.

### 1. Title and Description

```markdown
# Skill: <Skill Name>

<One-paragraph description of what this skill does and when it's useful.>
```

### 2. When to Use

```markdown
## When to Use

- Bullet list of triggers / situations where this skill applies
- Be specific — "when the user asks to create a new API endpoint" not "when needed"
```

### 3. Instructions

```markdown
## Instructions

Step-by-step instructions the agent should follow. This is the core of the skill.

1. Numbered steps for sequential workflows
2. Each step should be concrete and actionable
3. Include decision points: "If X, do Y. Otherwise, do Z."
```

### 4. Output Format

```markdown
## Output Format

Describe what the skill produces:
- Files created (with paths)
- Format/structure of the output
- Any conventions to follow
```

### 5. Examples

```markdown
## Examples

At least one concrete example showing input → output.
```

## Optional Sections

- **Prerequisites** — tools, files, or context needed before the skill can run
- **Constraints** — things the skill should never do
- **References** — links to related skills, docs, or specs

## Principles

1. **Self-contained** — bundle the needed context and explicitly link supporting resources with conditions for loading them.
2. **Tool-agnostic** — write instructions that work with any AI coding tool, not just one.
3. **Concrete** — prefer specific instructions over vague guidance. "Create a file at `path/to/file`" beats "create the necessary files."
4. **Idempotent where possible** — running the skill twice shouldn't break things.
5. **Tested** — before committing, verify the skill produces correct output on at least one real input.

## Bundle Structure and Loading

Follow the [Skills Directory file structure guide](https://www.skillsdirectory.com/docs/skill-file-structure) and its [frontmatter reference](https://www.skillsdirectory.com/docs/skill-md-format). Our `skill-` prefix and required body sections above are repository conventions.

```text
skill-example/
├── SKILL.md
├── references/             # Optional: detailed instructions and examples
├── scripts/                # Optional: runnable helpers
├── templates/              # Optional: files adapted into output
└── assets/                 # Optional: static files copied into output
```

Start with `SKILL.md`; add only directories the workflow needs. A skill is self-contained as a bundle, not necessarily as one file. Link supporting files and say when to read, execute, copy, or adapt each one. Resolve Markdown links relative to their containing file; explicitly identify skill-root paths used in commands. Discovery loads metadata, invocation loads the entrypoint, and task-specific references are read only when needed. Do not require reading every reference upfront.

Use lowercase kebab-case for folders and reference filenames, lowercase names with extensions for scripts and assets, and target extensions in template names (`config.mk.template`, `handler.c.template`). `SKILL.md` remains uppercase. Generated output filenames may follow their target project's conventions.

Keep entrypoints within 500 lines, references within 200, scripts within 300, and templates within 100 where practical. These are upstream recommendations, not format validity limits: an indivisible template may remain larger when splitting would make it unsafe to adapt. Record justified exceptions in `docs/skill-structure.org`. Static assets have no line limit. Move long conditional procedures to references and complete generated file skeletons to templates; never truncate code to meet a size target.

Frontmatter must start on the first line, close with `---`, and parse as a YAML mapping with nonempty string `name` and `description` fields. Names use lowercase letters, digits, and hyphens and match the containing folder. Keep descriptions focused on capability and triggers; under 200 characters is the upstream discovery recommendation, not a rejection threshold. Preserve useful trigger distinctions. Optional metadata is allowed when supported by the target tool; do not invent required fields.

## Validation

Run `make validate-skills` after creating or modifying skills and `make tests` before completing a repository change. To check just one bundle, run `bash scripts/validate-skills.sh skills/skill-skill-writer`. The checker validates YAML, names, required local headings, resource directories, Markdown file links, and reports size recommendations. Review the instructions and a concrete input/output example as well; structural checks cannot establish workflow quality. Check inline command paths manually, since they can refer to generated output or external projects.

Validation requires Fedora packages `bash`, `coreutils`, `gawk`, and `yq` (Mike Farah v4); `make tests` also requires `make`, `ShellCheck`, `git`, `diffutils`, `findutils`, and `ripgrep` for regression checks. No compilation is needed.
