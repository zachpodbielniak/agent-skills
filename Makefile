# agent-skills — install/uninstall skills and agents for Claude Code & OpenCode
#
# Claude Code:  skills → ~/.claude/commands/<skill-name>.md (slash commands)
#               agents → ~/.claude/agents/<agent-name>.md
# OpenCode:     agents → ~/.config/opencode/agents/<agent-name>.md
#               skills → ~/.config/opencode/skills/<skill-name>.md
#
# All installs are symlinks — editing the source files updates everywhere.

SHELL := /bin/bash

REPO_DIR  := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
SKILLS_DIR := $(REPO_DIR)/skills
AGENTS_DIR := $(REPO_DIR)/agents

# Target directories
CLAUDE_COMMANDS := $(HOME)/.claude/commands
CLAUDE_AGENTS   := $(HOME)/.claude/agents
OPENCODE_AGENTS := $(HOME)/.config/opencode/agents
OPENCODE_SKILLS := $(HOME)/.config/opencode/skills

# Discover all skills and agents (directory names only, skip README)
SKILL_NAMES := $(notdir $(patsubst %/skill.md,%,$(wildcard $(SKILLS_DIR)/*/skill.md)))
AGENT_NAMES := $(notdir $(patsubst %/agent.md,%,$(wildcard $(AGENTS_DIR)/*/agent.md)))

.PHONY: install uninstall list upgrade help

help: ## Show this help
	@echo "agent-skills — install skills and agents for Claude Code & OpenCode"
	@echo ""
	@echo "Targets:"
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | \
		awk -F ':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'
	@echo ""
	@echo "Skills:  $(SKILL_NAMES)"
	@echo "Agents:  $(AGENT_NAMES)"

install: install-claude install-opencode ## Install skills/agents for all tools
	@echo ""
	@echo "Done. Installed $(words $(SKILL_NAMES)) skill(s), $(words $(AGENT_NAMES)) agent(s)."

install-claude: ## Install skills and agents for Claude Code
	@mkdir -p $(CLAUDE_COMMANDS) $(CLAUDE_AGENTS)
	@for skill in $(SKILL_NAMES); do \
		src="$(SKILLS_DIR)/$$skill/skill.md"; \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
		fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  claude  /$$skill → $$src"; \
	done
	@for agent in $(AGENT_NAMES); do \
		src="$(AGENTS_DIR)/$$agent/agent.md"; \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
		fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  claude  agent $$agent → $$src"; \
	done

install-opencode: ## Install agents and skills for OpenCode
	@mkdir -p $(OPENCODE_AGENTS) $(OPENCODE_SKILLS)
	@for agent in $(AGENT_NAMES); do \
		src="$(AGENTS_DIR)/$$agent/agent.md"; \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
		fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  opencode agent $$agent → $$src"; \
	done
	@for skill in $(SKILL_NAMES); do \
		src="$(SKILLS_DIR)/$$skill/skill.md"; \
		dst="$(OPENCODE_SKILLS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
		fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  opencode skill $$skill → $$src"; \
	done

uninstall: ## Remove all installed symlinks
	@echo "Removing Claude Code commands..."
	@for skill in $(SKILL_NAMES); do \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
			echo "  removed $$dst"; \
		fi; \
	done
	@echo "Removing Claude Code agents..."
	@for agent in $(AGENT_NAMES); do \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
			echo "  removed $$dst"; \
		fi; \
	done
	@echo "Removing OpenCode agents..."
	@for agent in $(AGENT_NAMES); do \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
			echo "  removed $$dst"; \
		fi; \
	done
	@echo "Removing OpenCode skills..."
	@for skill in $(SKILL_NAMES); do \
		dst="$(OPENCODE_SKILLS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			rm -f "$$dst"; \
			echo "  removed $$dst"; \
		fi; \
	done
	@echo "Done."

list: ## List installed symlinks and their targets
	@echo "=== Claude Code commands ($(CLAUDE_COMMANDS)) ==="
	@found=0; \
	for skill in $(SKILL_NAMES); do \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			target=$$(readlink -f "$$dst"); \
			echo "  /$$skill → $$target"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "  (none installed)" || true
	@echo ""
	@echo "=== Claude Code agents ($(CLAUDE_AGENTS)) ==="
	@found=0; \
	for agent in $(AGENT_NAMES); do \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			target=$$(readlink -f "$$dst"); \
			echo "  $$agent → $$target"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "  (none installed)" || true
	@echo ""
	@echo "=== OpenCode agents ($(OPENCODE_AGENTS)) ==="
	@found=0; \
	for agent in $(AGENT_NAMES); do \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			target=$$(readlink -f "$$dst"); \
			echo "  $$agent → $$target"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "  (none installed)" || true
	@echo ""
	@echo "=== OpenCode skills ($(OPENCODE_SKILLS)) ==="
	@found=0; \
	for skill in $(SKILL_NAMES); do \
		dst="$(OPENCODE_SKILLS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			target=$$(readlink -f "$$dst"); \
			echo "  $$skill → $$target"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "  (none installed)" || true

upgrade: ## Pull latest changes and reinstall
	@echo "Pulling latest..."
	git pull
	@echo ""
	$(MAKE) install
