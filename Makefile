# Shared copies live in ~/.agents; tool-specific entries link to those copies.
SHELL := /bin/bash
.DEFAULT_GOAL := help

AGENTS_HOME ?= $(HOME)/.agents
CLAUDE_DIR ?= $(HOME)/.claude
GROK_DIR ?= $(HOME)/.grok
OPENCODE_DIR ?= $(HOME)/.config/opencode
export AGENTS_HOME CLAUDE_DIR GROK_DIR OPENCODE_DIR

.PHONY: help install install-skills install-agents install-claude install-grok \
	install-opencode uninstall uninstall-skills uninstall-agents list list-skills \
	list-agents upgrade upgrade-skills upgrade-agents tests tests-skills-cli validate-skills tests-c-project

SKILLS_CLI_VERSION ?= 1.5.25
export SKILLS_CLI_VERSION

help: ## Show targets and usage examples
	@echo 'Install shared copies and tool links: make install'
	@echo 'Preview in a temporary home: make install HOME=/tmp/agent-skills-home'
	@awk -F ':.*## ' '/^[a-z-]+:.*##/ {printf "  %-20s %s\n", $$1, $$2}' Makefile

install: ## Copy all skills and agents; link Claude, Grok, and OpenCode agents
	@bash scripts/install.sh install all all

install-skills install-agents: ## Install only skills or agents for all tools
	@bash scripts/install.sh install $(patsubst install-%,%,$@) all

install-claude install-grok install-opencode: ## Install shared copies and selected tool links
	@bash scripts/install.sh install all $(patsubst install-%,%,$@)

uninstall: ## Remove owned links and archive this install's shared entries
	@bash scripts/install.sh uninstall all all

uninstall-skills uninstall-agents: ## Uninstall only skills or agents
	@bash scripts/install.sh uninstall $(patsubst uninstall-%,%,$@) all

list: ## List shared installations and tool links
	@bash scripts/install.sh list all all

list-skills list-agents: ## List installed skills or agents
	@bash scripts/install.sh list $(patsubst list-%,%,$@) all

upgrade: ## Pull latest and reinstall everything
	git pull --ff-only
	$(MAKE) install

upgrade-skills upgrade-agents: ## Pull latest and reinstall skills or agents
	git pull --ff-only
	$(MAKE) $(patsubst upgrade-%,install-%,$@)

validate-skills: ## Validate metadata, bundle structure, links, and size guidance
	bash scripts/validate-skills.sh

tests: validate-skills tests-bash-project tests-asd-ste100 ## Run structure checks, ShellCheck, and isolated installation tests
	shellcheck scripts/install.sh scripts/validate-skills.sh tests/install.sh tests/skills-cli.sh tests/skill-structure.sh tests/c-project.sh tests/bash-project.sh
	bash tests/skill-structure.sh
	bash tests/install.sh

tests-c-project: ## Compile and exercise C reference contracts (requires GCC and GLib development files)
	shellcheck tests/c-project.sh
	bash tests/c-project.sh

.PHONY: tests-bash-project
tests-bash-project: ## Check Bash template syntax, lint, and actual input/error behavior
	shellcheck tests/bash-project.sh
	bash tests/bash-project.sh

.PHONY: tests-asd-ste100
tests-asd-ste100: ## Check the STE linter's findings, skipped markup, and usage errors
	shellcheck tests/asd-ste100.sh
	bash tests/asd-ste100.sh

tests-skills-cli: ## Verify npx skills discovery and installation (requires npm/network)
	shellcheck tests/skills-cli.sh
	bash tests/skills-cli.sh
