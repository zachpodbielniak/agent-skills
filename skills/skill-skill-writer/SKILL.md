---
name: skill-skill-writer
description: >
  Create or update reusable skill bundles following Skills Directory structure and repository conventions. Use when writing a new skill or formalizing a repeatable workflow.
---

# Skill: Skill Writer

Creates well-structured skill files following the agent-skills standard format. This is the meta-skill — use it to bootstrap new skills that are self-contained, well-documented, and follow project conventions.

## When to Use

- The user asks to create a new skill
- The user describes a repeatable task that should be captured as a reusable skill
- An existing workflow needs to be formalized into a skill file

## Prerequisites

- Access to the `agent-skills` repository (or a project using its conventions)
- The repository format spec at [../README.md](../README.md) for reference

## Instructions

1. **Determine the skill's purpose.** If the user hasn't fully described it, ask:
   - What task does this skill perform?
   - What input does it need? What output does it produce?
   - Are there any tools, languages, or frameworks involved?

2. **Choose a name.** Use `lowercase-kebab-case`. The name should be:
   - Descriptive: `api-endpoint-writer` not `writer`
   - Action-oriented: prefer verbs or verb-noun pairs
   - Unique within the `skills/` directory

3. **Create the directory and file:**
   ```
   skills/skill-<skill-name>/SKILL.md
   ```

4. **Plan the bundle.** Start with `SKILL.md`. Put extended instructions and examples in `references/`, runnable helpers in `scripts/`, adaptable output skeletons in `templates/`, and static output files in `assets/`. Create only needed directories. Use lowercase kebab-case resource names and include the target extension in template names, such as `handler.c.template`.

5. **Write the skill file** using the template below. Include the repository-required sections; Prerequisites and Constraints are optional when they add no useful information. Keep the essential workflow and constraints in the entrypoint. Link every supporting resource at the relevant step and say when to read, execute, copy, or adapt it. Resolve links relative to the containing file and label skill-root command paths explicitly.

   Follow the [Skills Directory structure guide](https://www.skillsdirectory.com/docs/skill-file-structure). Aim for at most 500 lines in `SKILL.md`, 200 per reference, 300 per script, and 100 per template. These are recommendations, not parser limits. Preserve complete code; document justified indivisible-file exceptions in `docs/skill-structure.org`. Load references only when the current task needs them.

6. **Validate the skill:**
   - Parse the YAML frontmatter: delimiters begin on line one, and `name` and `description` are nonempty strings. The name uses lowercase letters, digits, and hyphens and exactly matches the `skill-` directory name.
   - Describe both capability and trigger in `description`; aim for under 200 characters without losing important discovery boundaries. Optional metadata depends on the target tool; do not require it universally.
   - Run `bash scripts/validate-skills.sh skills/skill-<skill-name>` from the repository root, then `make tests`. Review warnings, local resource links, and command paths. Outside this repository, perform equivalent checks using the format rules here.
   - Read it cold — could someone follow these instructions without any other context?
   - Check that the example is concrete and realistic
   - Verify file paths and commands are correct
   - Ensure no external dependencies are assumed without being listed in Prerequisites

7. **Announce the result** to the user with the file path and a brief summary.

## Template

```markdown
---
name: skill-<skill-name>
description: >
  Brief description of what this skill does and when to trigger it.
  Include keywords that help tools match this skill to user requests.
---

# Skill: <Skill Name>

<One paragraph: what this skill does, who it's for, and why it exists.>

## When to Use

- <Specific trigger or situation>
- <Another trigger>

## Prerequisites

- <Tool, file, or context required>
- <Or "None" if truly standalone>

## Instructions

1. <First concrete step>
2. <Second step>
3. <Continue with numbered steps for the workflow>
   - Include decision branches: "If X, do Y. Otherwise, do Z."
   - Reference specific file paths, commands, or formats
4. <Final step>

## Output Format

- <What files are created, and where>
- <Structure or format of the output>
- <Any naming conventions>

## Examples

### Example: <Brief description>

**Input:** <What the user provides or requests>

**Result:**

<Show the actual output — file contents, terminal output, etc.>

## Constraints

- <Things this skill should never do>
- <Boundaries and safety rails>
```

## Output Format

- Creates `skills/skill-<skill-name>/SKILL.md`
- File follows the template above with all required sections populated
- Content is self-contained and tool-agnostic

## Examples

### Example: Creating a "git-commit-message" skill

**Input:** "Create a skill for writing conventional commit messages"

**Result:** Creates `skills/skill-git-commit-message/SKILL.md` with:
- Description of conventional commits format
- Instructions for analyzing staged changes
- Template for generating the commit message
- Examples showing real diffs mapped to commit messages
- Constraints: don't amend without permission, don't push

## Constraints

- Create skill bundles under `skills/` with `skill-` directory names; record any justified size exceptions in the repository audit document
- Preserve existing content when updating a skill; an explicit request to update it authorizes that change
- Always include at least one concrete example — no placeholder text
- Keep skills tool-agnostic unless the skill is inherently tool-specific
