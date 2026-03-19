# agent-skills

A curated collection of reusable **skills** and **agents** for CLI agentic coding tools.

Works with [Claude Code](https://claude.com/claude-code) (`CLAUDE.md`, `skills/`), [OpenCode](https://opencode.ai) (`AGENTS.md`, `agents/`), and other tools that follow similar conventions.

## What Are Skills?

A **skill** is a self-contained markdown file that instructs an AI agent how to perform a specific task. Skills are task-oriented — they define *what* to do and *how* to do it.

Skills live in `skills/<skill-name>/skill.md`.

## What Are Agents?

An **agent** is a markdown file that defines a specialized agent persona with specific capabilities and constraints. Agents are role-oriented — they define *who* the agent is and *what it can do*.

Agents live in `agents/<agent-name>/agent.md`.

Agents may reference skills they depend on.

## Directory Structure

```
agent-skills/
├── LICENSE                    AGPLv3
├── README.md                  This file
├── CLAUDE.md                  Claude Code entry point (includes AGENTS.md)
├── AGENTS.md                  OpenCode entry point / main instructions
├── skills/
│   ├── README.md              Skill format specification
│   ├── skill-writer/
│   │   └── skill.md           Meta-skill: writes new skills
│   └── agent-writer/
│       └── skill.md           Skill: writes new agents
└── agents/
    ├── README.md              Agent format specification
    └── skill-writer/
        └── agent.md           Agent: specializes in writing skills
```

## Usage

**Option A — Copy into your project:**

Copy the `skills/` and/or `agents/` directories (or individual entries) into your project. Reference them from your `CLAUDE.md` or `AGENTS.md`.

**Option B — Git submodule:**

```bash
git submodule add git@gitlab.com:zachpodbielniak/agent-skills.git agent-skills
```

Then reference paths like `agent-skills/skills/skill-writer/skill.md` from your project's instructions.

**Option C — Cherry-pick:**

Browse the collection, copy individual skill/agent files that are useful to you.

## Contributing

1. Skills go in `skills/<skill-name>/skill.md` — see `skills/README.md` for the format spec
2. Agents go in `agents/<agent-name>/agent.md` — see `agents/README.md` for the format spec
3. Use lowercase-kebab-case for directory names
4. Each skill/agent must be self-contained — include all context needed
5. Keep files tool-agnostic where possible

## License

AGPLv3 — see [LICENSE](LICENSE).
