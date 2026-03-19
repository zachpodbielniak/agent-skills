# Skills — Format Specification

A **skill** is a self-contained markdown file that instructs an AI agent how to perform a specific task. Skills are the building blocks of agent workflows.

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

1. **Self-contained** — include all context needed. Don't assume the reader has seen other files.
2. **Tool-agnostic** — write instructions that work with any AI coding tool, not just one.
3. **Concrete** — prefer specific instructions over vague guidance. "Create a file at `path/to/file`" beats "create the necessary files."
4. **Idempotent where possible** — running the skill twice shouldn't break things.
5. **Tested** — before committing, verify the skill produces correct output on at least one real input.
