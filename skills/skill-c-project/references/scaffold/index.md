# scaffold workflow

Read the shared [C conventions](../conventions.md) first. Follow the steps relevant to the task; optional variants are loaded only when selected.

For a new project read [architecture](../architecture.md) before choosing the layout. Add [CLI/TUI](../cli-tui.md), [daemon](../daemon-services.md), [GTK](../gtk-clients.md), or [web](../web-applications.md) only for requested surfaces. Select [configuration](../configuration.md), [plugins](../modules-and-plugins.md), and [backends](../backends.md) when those features are needed. The file templates below are starting points to adapt to these contracts, not a mandate to enable every subsystem.

- [GObject Design Principles](guide-gobject-design-principles.md)
- [Step 1: Gather Requirements](guide-step-1-gather-requirements.md)
- [Step 2: Derive Naming Conventions](guide-step-2-derive-naming-conventions.md)
- [Step 3: Create Directory Structure](guide-step-3-create-directory-structure.md)
- [Step 4: Generate `config.mk`](guide-step-4-generate-config-mk.md)
- [Step 5: Generate `rules.mk`](guide-step-5-generate-rules-mk.md)
- [Step 6: Generate `Makefile`](guide-step-6-generate-makefile.md)
- [Step 7: Generate `src/` Boilerplate Files](guide-step-7-generate-src-boilerplate-files.md)
- [Step 8: Generate `src/main.c` (executable and both modes only)](guide-step-8-generate-src-main-c-executable-and-both-modes-only.md)
- [Step 9: Generate Module System (if enabled)](guide-step-9-generate-module-system-if-enabled.md)
- [Step 10: Generate Test Scaffold](guide-step-10-generate-test-scaffold.md)
- [Step 11: Generate `data/` Contents (if data folder enabled)](guide-step-11-generate-data-contents-if-data-folder-enabled.md)
- [Step 12: Generate `docs/` Scaffold](guide-step-12-generate-docs-scaffold.md)
- [Step 13: Generate Root Files](guide-step-13-generate-root-files.md)
- [Step 13b: Generate Container Support (if enabled)](guide-step-13b-generate-container-support-if-enabled.md)
- [Step 14: Initialize Git and Submodules](guide-step-14-initialize-git-and-submodules.md)
- [Library-only mode generates:](guide-library-only-mode-generates.md)
- [Both mode + modules + config generates:](guide-both-mode-modules-config-generates.md)
- [Example 1: Library-only project](guide-example-1-library-only-project.md)
- [Example 2: Full application with modules and config](guide-example-2-full-application-with-modules-and-config.md)
- [Code Style](guide-code-style.md)
- [GObject Type Design](guide-gobject-type-design.md)
- [Build System](guide-build-system.md)
- [Related Skills](guide-related-skills.md)


Generates a complete GLib/GObject C project skeleton using the shared architecture and conventions.
Supports three build modes — library-only, executable-only, or both — with optional
module/plugin system, YAML+C configuration, container deployment, and GObject Introspection.
The output is a ready-to-build project with a single initial GObject type, test scaffold,
documentation structure, and all build infrastructure in place.

## When to Use

- Creating a new GLib/GObject C project from scratch
- User says "new project", "create project", "scaffold", "bootstrap"
- Starting a new library, CLI tool, daemon, or application using GObject
- Setting up a project with the three-file Makefile system (config.mk / rules.mk / Makefile)
- When module/plugin system scaffolding is needed

## Prerequisites

- `gcc` compiler
- `pkg-config`
- GLib 2.0 development headers (`glib2-devel` on Fedora, `libglib2.0-dev` on Debian)
- `git` (for repo initialization and submodules)
- GNU `make`
- For config system: `libyaml-devel` (yaml-0.1 pkg-config)


## Output Format

## Examples

## Constraints
