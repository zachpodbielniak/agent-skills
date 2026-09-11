# Agents — Format Specification

An **agent** is a markdown file that defines a specialized agent persona with specific capabilities and constraints. Agents are role-oriented — they define a focused expert that can be invoked for a category of work.

## File Location

```
agents/agent-<agent-name>/agent.md
```

Directory names use `lowercase-kebab-case` with an `agent-` prefix (e.g., `agent-skill-writer`). The file is always named `agent.md`.

## Required Sections

Every agent file must include these sections:

Include YAML frontmatter before the title with `name` (the `agent-<name>` identifier) and a concise `description`. Claude Code uses these fields to discover installed agents; other tool-specific metadata is optional.

### 1. Title and Description

```markdown
---
name: agent-example
description: A focused description of when to use this agent.
---

# Agent: <Agent Name>

<One-paragraph description of this agent's role and expertise.>
```

### 2. Capabilities

```markdown
## Capabilities

What this agent can do:
- Bullet list of specific capabilities
- Be concrete: "reads and analyzes existing skill files" not "understands skills"
```

### 3. Skills

```markdown
## Skills

Skills this agent uses (relative paths from repo root):
- `skills/skill-<skill-name>/skill.md` — brief description of how/when it's used
```

If the agent doesn't use any skills, include the section with "None — this agent operates from its own instructions."

### 4. Instructions

```markdown
## Instructions

How this agent should behave when invoked. Include:
- What it does first (gather context, ask questions, etc.)
- Its workflow for typical tasks
- How it handles edge cases
- How it communicates with the user
```

### 5. Constraints

```markdown
## Constraints

Hard boundaries on what this agent should NOT do:
- Files/directories it should not modify
- Actions it should not take without confirmation
- Scope limits — what's out of bounds
```

## Optional Sections

- **Tools** — specific tools or commands the agent should use
- **Personality** — tone, communication style, verbosity level
- **Examples** — sample interactions showing the agent in action

## Principles

1. **Focused** — each agent should have a clear, narrow specialty. A "does everything" agent is just a chatbot.
2. **Composable** — agents should reference skills rather than duplicating instructions. If two agents need the same capability, extract it into a skill.
3. **Bounded** — explicit constraints prevent scope creep and accidents. When in doubt, add a constraint.
4. **Observable** — agents should communicate what they're doing and why, not silently take actions.
5. **Defensive** — agents should validate inputs and handle errors gracefully, not assume everything will work.
