# agent-skills — Project Instructions

This repository is a collection of reusable skills and agents for CLI agentic coding tools.

## Directory Conventions

| Path | Purpose |
|------|---------|
| `skills/skill-<name>/SKILL.md` | Task-oriented instruction files |
| `agents/agent-<name>/agent.md` | Role-oriented agent definitions |
| `skills/README.md` | Skill format specification |
| `agents/README.md` | Agent format specification |

## File Naming

- Skills are always named `SKILL.md` inside their directory (uppercase for OpenCode compatibility)
- Agents are always named `agent.md` inside their directory
- Skill directory names use `skill-` prefix: `skill-<name>`
- Agent directory names use `agent-` prefix: `agent-<name>`
- Names after the prefix use `lowercase-kebab-case`

## How to Add a Skill

1. Create `skills/skill-<skill-name>/SKILL.md`
2. Follow the template in `skills/README.md`
3. Include YAML frontmatter with `name` and `description` fields (used by tools for command discovery)
4. Include sections: Description, When to Use, Instructions, Output Format, Examples
5. Ensure the skill is self-contained — no external dependencies on other files unless explicitly referenced

## How to Add an Agent

1. Create `agents/agent-<agent-name>/agent.md`
2. Follow the template in `agents/README.md`
3. Include sections: Description, Capabilities, Skills, Instructions, Constraints
4. Reference any skills the agent depends on with relative paths

## Standards

- All skills and agents should be tool-agnostic where possible
- Write for clarity — another human or AI should be able to follow the instructions cold
- Be specific about inputs, outputs, and edge cases
- Include at least one concrete example in every skill
