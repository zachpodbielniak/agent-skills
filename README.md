# agent-skills

A curated collection of reusable **skills** and **agents** for CLI agentic coding tools.

Works with [Claude Code](https://claude.com/claude-code) (`CLAUDE.md`, `skills/`), [OpenCode](https://opencode.ai) (`AGENTS.md`, `agents/`), and other tools that follow similar conventions.

## What Are Skills?

A **skill** is a self-contained markdown file that instructs an AI agent how to perform a specific task. Skills are task-oriented — they define *what* to do and *how* to do it.

Skills live in `skills/skill-<name>/SKILL.md`.

## What Are Agents?

An **agent** is a markdown file that defines a specialized agent persona with specific capabilities and constraints. Agents are role-oriented — they define *who* the agent is and *what it can do*.

Agents live in `agents/agent-<name>/agent.md`.

Agents may reference skills they depend on.

## Directory Structure

```
agent-skills/
├── LICENSE                           AGPLv3
├── README.md                         This file
├── CLAUDE.md                         Claude Code entry point (includes AGENTS.md)
├── AGENTS.md                         OpenCode entry point / main instructions
├── skills/
│   ├── README.md                     Skill format specification
│   ├── skill-skill-writer/           Meta-skill: writes new skills
│   ├── skill-agent-writer/           Skill: writes new agents
│   ├── skill-bash-project/           Bash commands, filters, wrappers, state, and workflows
│   ├── skill-review/                 Review, repair code/docs/tests, and complete PR integration
│   ├── skill-c-project/              C libraries, CLI/TUI, daemons, GTK/web, plugins, builds
│   ├── skill-dotfiles-script/        Create scripts following dotfiles conventions
│   ├── skill-port-to-crispy/         Port Python scripts to crispy C
│   ├── skill-para-code/              Run PARA CODE pipeline for knowledge ingestion
│   ├── skill-steam-frame/            Build, launch and debug Linux software on the Steam Frame
│   ├── skill-asd-ste100/             Write, convert and lint ASD-STE100 Simplified Technical English
│   └── skill-bootstrap-libreclaw-agent/  Load a libreclaw persona + agent_memories
└── agents/
    ├── README.md                     Agent format specification
    ├── agent-skill-writer/           Agent: specializes in writing skills
    ├── agent-code-reviewer/          Agent: reviews code for quality
    └── agent-test-writer/            Agent: writes tests
```

## Usage

**Install skills with the [skills CLI](https://github.com/vercel-labs/skills):**

```bash
npx skills add git@git-ssh.podbielniak.com:zachpodbielniak/agent-skills
```

Use a clone URL you can access; the SSH URL above uses your existing Git authentication. Full HTTPS Git clone URLs also work. The `owner/repo` shorthand targets GitHub, so use the full URL for this repository.

```bash
# Preview available skills without installing
npx skills add git@git-ssh.podbielniak.com:zachpodbielniak/agent-skills --list
# Install one skill globally for OpenCode
npx skills add git@git-ssh.podbielniak.com:zachpodbielniak/agent-skills --skill skill-c-project --agent opencode --global
# Install from a local checkout
npx skills add ./agent-skills
```

Requires Node.js/npm (`npx`) and Git. Installation defaults to the current project; add `--global` for user-wide installation. The existing `skills/skill-*/SKILL.md` layout and YAML frontmatter are discovered directly; no npm package or root `SKILL.md` is needed. Skill bundles include their reference files. The CLI installs skills only; use `make install-agents` for this repository's agent definitions.

**Install for your user:**

```bash
make install
```

Copies complete skill bundles into `~/.agents/skills/` and agent files into `~/.agents/agents/`, then creates per-entry links for Claude Code and Grok Build. OpenCode reads shared skills directly and gets agent links in `~/.config/opencode/agents/`; Codex reads shared skills directly. Installed copies remain independent of this checkout. Replaced content is archived under `~/.agents/.agent-skills-backups/`.

See [installation documentation](docs/installation.org) for paths, tool compatibility limits, migration, overrides, uninstall, and `make tests`.

**Option A — Copy into your project:**

Copy the `skills/` and/or `agents/` directories (or individual entries) into your project. Reference them from your `CLAUDE.md` or `AGENTS.md`.

**Option B — Git submodule:**

```bash
git submodule add git@gitlab.com:zachpodbielniak/agent-skills.git agent-skills
```

Then reference paths like `agent-skills/skills/skill-skill-writer/SKILL.md` from your project's instructions.

**Option C — Cherry-pick:**

Browse the collection, copy individual skill/agent files that are useful to you.

## Contributing

1. Skills go in `skills/skill-<name>/SKILL.md` — see `skills/README.md` for the format spec
2. Agents go in `agents/agent-<name>/agent.md` — see `agents/README.md` for the format spec
3. Use `skill-` prefix for skill dirs, `agent-` prefix for agent dirs
4. Use lowercase-kebab-case for names after the prefix
5. Each skill/agent must be self-contained — include all context needed
6. Keep files tool-agnostic where possible

## License

AGPLv3 — see [LICENSE](LICENSE).
