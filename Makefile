# agent-skills — install/uninstall skills and agents for Claude Code & OpenCode
#
# Claude Code:  skills → ~/.claude/commands/<skill-name>.md (slash commands)
#               agents → ~/.claude/agents/<agent-name>.md
# OpenCode:     agents → ~/.config/opencode/agents/<agent-name>.md
#               skills → ~/.config/opencode/skills/<skill-name>/SKILL.md
#
# All installs are symlinks — editing the source files updates everywhere.

SHELL := /bin/bash

REPO_DIR   := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
SKILLS_DIR := $(REPO_DIR)/skills
AGENTS_DIR := $(REPO_DIR)/agents

# Target directories
CLAUDE_COMMANDS := $(HOME)/.claude/commands
CLAUDE_AGENTS   := $(HOME)/.claude/agents
OPENCODE_AGENTS := $(HOME)/.config/opencode/agents
OPENCODE_SKILLS := $(HOME)/.config/opencode/skills

# Discover all skills and agents (directory names only, skip README)
SKILL_NAMES := $(notdir $(patsubst %/SKILL.md,%,$(wildcard $(SKILLS_DIR)/*/SKILL.md)))
AGENT_NAMES := $(notdir $(patsubst %/agent.md,%,$(wildcard $(AGENTS_DIR)/*/agent.md)))

.PHONY: install install-skills install-agents \
        uninstall uninstall-skills uninstall-agents \
        list list-skills list-agents \
        upgrade upgrade-skills upgrade-agents \
        install-claude install-opencode help

help: ## Show this help
	@echo "agent-skills — install skills and agents for Claude Code & OpenCode"
	@echo ""
	@echo "Targets:"
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | \
		awk -F ':.*## ' '{printf "  %-18s %s\n", $$1, $$2}'
	@echo ""
	@echo "Skills:  $(SKILL_NAMES)"
	@echo "Agents:  $(AGENT_NAMES)"

# ============================================================================
# Install
# ============================================================================

install: install-skills install-agents ## Install everything
	@echo ""
	@echo "Done. Installed $(words $(SKILL_NAMES)) skill(s), $(words $(AGENT_NAMES)) agent(s)."

install-skills: ## Install skills for all tools
	@mkdir -p $(CLAUDE_COMMANDS) $(OPENCODE_SKILLS)
	@for skill in $(SKILL_NAMES); do \
		src="$(SKILLS_DIR)/$$skill/SKILL.md"; \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  claude  /$$skill → $$src"; \
	done
	@for skill in $(SKILL_NAMES); do \
		mkdir -p "$(OPENCODE_SKILLS)/$$skill"; \
		src="$(SKILLS_DIR)/$$skill/SKILL.md"; \
		dst="$(OPENCODE_SKILLS)/$$skill/SKILL.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  opencode skill $$skill → $$src"; \
	done

install-agents: ## Install agents for all tools
	@mkdir -p $(CLAUDE_AGENTS) $(OPENCODE_AGENTS)
	@for agent in $(AGENT_NAMES); do \
		src="$(AGENTS_DIR)/$$agent/agent.md"; \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  claude  agent $$agent → $$src"; \
	done
	@for agent in $(AGENT_NAMES); do \
		src="$(AGENTS_DIR)/$$agent/agent.md"; \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  opencode agent $$agent → $$src"; \
	done

install-claude: ## Install skills and agents for Claude Code only
	@mkdir -p $(CLAUDE_COMMANDS) $(CLAUDE_AGENTS)
	@for skill in $(SKILL_NAMES); do \
		src="$(SKILLS_DIR)/$$skill/SKILL.md"; \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  claude  /$$skill → $$src"; \
	done
	@for agent in $(AGENT_NAMES); do \
		src="$(AGENTS_DIR)/$$agent/agent.md"; \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  claude  agent $$agent → $$src"; \
	done

install-opencode: ## Install skills and agents for OpenCode only
	@mkdir -p $(OPENCODE_AGENTS) $(OPENCODE_SKILLS)
	@for agent in $(AGENT_NAMES); do \
		src="$(AGENTS_DIR)/$$agent/agent.md"; \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  opencode agent $$agent → $$src"; \
	done
	@for skill in $(SKILL_NAMES); do \
		mkdir -p "$(OPENCODE_SKILLS)/$$skill"; \
		src="$(SKILLS_DIR)/$$skill/SKILL.md"; \
		dst="$(OPENCODE_SKILLS)/$$skill/SKILL.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; fi; \
		ln -sf "$$src" "$$dst"; \
		echo "  opencode skill $$skill → $$src"; \
	done

# ============================================================================
# Uninstall
# ============================================================================

uninstall: uninstall-skills uninstall-agents ## Uninstall everything
	@echo "Done."

uninstall-skills: ## Uninstall skills from all tools
	@echo "Removing skills..."
	@for skill in $(SKILL_NAMES); do \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; echo "  removed $$dst"; fi; \
	done
	@for skill in $(SKILL_NAMES); do \
		dst="$(OPENCODE_SKILLS)/$$skill/SKILL.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; echo "  removed $$dst"; fi; \
	done

uninstall-agents: ## Uninstall agents from all tools
	@echo "Removing agents..."
	@for agent in $(AGENT_NAMES); do \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; echo "  removed $$dst"; fi; \
	done
	@for agent in $(AGENT_NAMES); do \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then rm -f "$$dst"; echo "  removed $$dst"; fi; \
	done

# ============================================================================
# List
# ============================================================================

list: list-skills list-agents ## List all installed symlinks

list-skills: ## List installed skills
	@echo "=== Skills ==="
	@echo ""
	@echo "  Claude Code ($(CLAUDE_COMMANDS)):"
	@found=0; \
	for skill in $(SKILL_NAMES); do \
		dst="$(CLAUDE_COMMANDS)/$$skill.md"; \
		if [ -L "$$dst" ]; then \
			echo "    /$$skill → $$(readlink -f "$$dst")"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "    (none installed)" || true
	@echo ""
	@echo "  OpenCode ($(OPENCODE_SKILLS)):"
	@found=0; \
	for skill in $(SKILL_NAMES); do \
		dst="$(OPENCODE_SKILLS)/$$skill/SKILL.md"; \
		if [ -L "$$dst" ]; then \
			echo "    $$skill → $$(readlink -f "$$dst")"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "    (none installed)" || true
	@echo ""

list-agents: ## List installed agents
	@echo "=== Agents ==="
	@echo ""
	@echo "  Claude Code ($(CLAUDE_AGENTS)):"
	@found=0; \
	for agent in $(AGENT_NAMES); do \
		dst="$(CLAUDE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			echo "    $$agent → $$(readlink -f "$$dst")"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "    (none installed)" || true
	@echo ""
	@echo "  OpenCode ($(OPENCODE_AGENTS)):"
	@found=0; \
	for agent in $(AGENT_NAMES); do \
		dst="$(OPENCODE_AGENTS)/$$agent.md"; \
		if [ -L "$$dst" ]; then \
			echo "    $$agent → $$(readlink -f "$$dst")"; \
			found=1; \
		fi; \
	done; \
	[ "$$found" = "0" ] && echo "    (none installed)" || true
	@echo ""

# ============================================================================
# Upgrade
# ============================================================================

upgrade: ## Pull latest and reinstall everything
	@echo "Pulling latest..."
	git pull
	@echo ""
	$(MAKE) install

upgrade-skills: ## Pull latest and reinstall skills
	@echo "Pulling latest..."
	git pull
	@echo ""
	$(MAKE) install-skills

upgrade-agents: ## Pull latest and reinstall agents
	@echo "Pulling latest..."
	git pull
	@echo ""
	$(MAKE) install-agents
