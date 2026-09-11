---
name: skill-gitctl
upstream_commit: 35ed3a8
description: >
  Manage GitHub, GitLab, Forgejo, and Gitea through gitctl. Use for multi-forge repositories, PRs, issues, releases, CI, mirrors, webhooks, and unified forge workflows.
---

# Skill: gitctl Usage

gitctl is a kubectl-like CLI for managing git repositories across multiple forge platforms. It provides a unified noun-verb command interface that auto-detects the forge from git remote URLs and delegates to the appropriate platform CLI tool (`gh` for GitHub, `glab` for GitLab, `fj` for Forgejo, `tea` for Gitea).

## When to Use

- When managing pull requests, issues, repos, releases, or other forge resources from the command line
- When the user needs to interact with GitHub, GitLab, Forgejo, or Gitea and wants a single unified interface
- When the user asks about `gitctl` or wants to know how to use it
- When scripting cross-forge workflows (e.g., mirroring, notifications, CI monitoring)
- When the user wants machine-readable output (JSON, YAML, CSV) from forge operations
- When previewing destructive operations with `--dry-run`

## Prerequisites

- `gitctl` must be installed and in `$PATH`
- At least one forge CLI tool must be installed:
  - GitHub: `gh` (https://cli.github.com/)
  - GitLab: `glab` (https://gitlab.com/gitlab-org/cli)
  - Forgejo: `fj` (https://forgejo.org/docs/latest/admin/command-line/)
  - Gitea: `tea` (https://gitea.com/gitea/tea)
- The forge CLI tool must be authenticated (e.g., `gh auth login`, `glab auth login`)
- For auto-detection: the current directory must be a git repo with a remote pointing to a supported forge

## Instructions

### Command Pattern

gitctl follows a **noun-verb** pattern:

```
gitctl [global-options] <noun> <verb> [args] [flags]
```

The noun identifies the resource type (pr, issue, repo, etc.) and the verb identifies the action (list, get, create, etc.).

**Exception:** The `api` command uses `gitctl api <METHOD> <endpoint>` instead of noun-verb, and `status` takes no verb.

### Global Options

These flags apply to **all** commands and must appear **before** the noun:

| Flag | Short | Description | Default |
|------|-------|-------------|---------|
| `--help` | `-h` | Show help | |
| `--version` | `-v` | Show version | |
| `--license` | | Show AGPLv3 license text | |
| `--dry-run` | `-n` | Print commands without executing | off |
| `--verbose` | | Enable verbose output (prints commands to stderr) | off |
| `--output FORMAT` | `-o` | Output format: `table`, `json`, `yaml`, `csv` | `table` |
| `--forge TYPE` | `-f` | Force forge: `github`, `gitlab`, `forgejo`, `gitea` | auto-detect |
| `--remote NAME` | `-r` | Git remote to resolve forge from | `origin` |
| `--config PATH` | `-c` | Configuration file path | `~/.config/gitctl/config.yaml` |
| `--repo OWNER/REPO` | `-R` | Override repository (bypasses git remote parsing) | auto-detect |

**Flag placement matters.** Global flags go before the noun:

```bash
# correct
gitctl -o json pr list
gitctl --dry-run pr merge 123

# wrong - flags after noun are passed to the verb handler
gitctl pr list -o json    # -o is NOT a global flag here
```

### Environment Variables

Environment variables provide defaults. CLI flags always take precedence.

| Variable | Description | Equivalent Flag |
|----------|-------------|-----------------|
| `GITCTL_CONFIG` | Configuration file path | `--config` |
| `GITCTL_FORGE` | Force forge type | `--forge` |
| `GITCTL_REMOTE` | Git remote name | `--remote` |
| `GITCTL_OUTPUT` | Output format | `--output` |
| `GITCTL_REPO` | Override repository (owner/repo) | `--repo` |
| `PAGER` | Pager for list output (default: `less -FRSX`) | n/a |

### Configuration

**Location:** `~/.config/gitctl/config.yaml` (or `$XDG_CONFIG_HOME/gitctl/config.yaml`)

```yaml
# Default output format: table, json, yaml, csv
output: table

# Default git remote to resolve forge from
remote: origin

# Fallback forge type if auto-detection fails
default_forge: github

# Forge-specific configuration
forges:
  github:
    hosts:
      - github.com
    cli: gh
  gitlab:
    hosts:
      - gitlab.com
    cli: glab
  forgejo:
    hosts:
      - codeberg.org
    cli: fj
  gitea:
    hosts: []
    cli: tea

# Command aliases (expanded before dispatch)
aliases:
  prl: "pr list"
  prc: "pr create"
  il: "issue list"
  ic: "issue create"
```

**Configuration precedence** (highest to lowest):

1. CLI flags (`--output json`)
2. Environment variables (`GITCTL_OUTPUT=json`)
3. Configuration file (`~/.config/gitctl/config.yaml`)
4. Built-in defaults (hardcoded)

**Managing configuration via CLI:**

```bash
gitctl config list                    # Show all config values
gitctl config get output              # Get a single value
gitctl config set output json         # Set a value
gitctl config set default_forge gitlab
```

### Forge Auto-Detection

gitctl resolves the forge type automatically:

1. Runs `git remote get-url <remote>` (default remote: `origin`)
2. Parses the URL (supports both HTTPS and SSH formats)
3. Extracts the hostname, owner, and repo name
4. Maps the hostname to a forge type using the `forges.*.hosts` config

**Override auto-detection:**
- `--forge github` forces a specific forge type
- `--repo owner/name` overrides the parsed owner/repo
- Both can be combined: `gitctl -f gitlab -R myorg/myrepo pr list`

**Self-hosted instances:** Add your hostname to the appropriate forge's `hosts` list in the config file:

```yaml
forges:
  gitlab:
    hosts:
      - gitlab.com
      - gitlab.mycompany.com
```

### Alias System

Aliases are defined in the config YAML under `aliases:` and are expanded before command lookup. Alias expansion prepends the alias value and appends any extra user arguments.

```yaml
aliases:
  prl: "pr list"
  prc: "pr create"
  myissues: "issue list --author @me"
```

```bash
gitctl prl --state closed
# expands to: gitctl pr list --state closed

gitctl myissues --limit 10
# expands to: gitctl issue list --author @me --limit 10
```

With `--verbose`, alias expansion is printed to stderr:

```
alias: prl -> pr list
```

---

### Command Reference


#### `pr` -- Pull Requests

Read [pr-pull-requests.md](references/pr-pull-requests.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `issue` -- Issues

Read [issue-issues.md](references/issue-issues.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `repo` -- Repositories

Read [repo-repositories.md](references/repo-repositories.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `release` -- Releases

Read [release-releases.md](references/release-releases.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `mirror` -- Repository Mirrors

Read [mirror-repository-mirrors.md](references/mirror-repository-mirrors.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `ci` -- CI Pipelines / Workflow Runs

Read [ci-ci-pipelines-workflow-runs.md](references/ci-ci-pipelines-workflow-runs.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `commit` -- Git Commits

Read [commit-git-commits.md](references/commit-git-commits.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `label` -- Labels

Read [label-labels.md](references/label-labels.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `notification` -- Notifications

Read [notification-notifications.md](references/notification-notifications.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `key` -- SSH / Deploy Keys

Read [key-ssh-deploy-keys.md](references/key-ssh-deploy-keys.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `webhook` -- Webhooks

Read [webhook-webhooks.md](references/webhook-webhooks.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `api` -- Raw API Passthrough

Read [api-raw-api-passthrough.md](references/api-raw-api-passthrough.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `status` -- Repository Overview

Read [status-repository-overview.md](references/status-repository-overview.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### `completion` -- Shell Completions

Read [completion-shell-completions.md](references/completion-shell-completions.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Behavioral Details

#### Output Formats

| Format | Flag | Description |
|--------|------|-------------|
| `table` | `-o table` | Human-readable columnar output with aligned headers (default) |
| `json` | `-o json` | Compact JSON array of resources |
| `yaml` | `-o yaml` | YAML serialization of resources |
| `csv` | `-o csv` | CSV format for list output |

For scripting, use `-o json` or `-o yaml` and pipe through `jq`/`yq`.

#### Dry-Run Mode

`--dry-run` (or `-n`) prints the command that **would** be executed (prefixed with `[dry-run]`) without actually running it. The executor returns a synthetic success result with empty stdout.

```bash
gitctl --dry-run pr merge 123
# [dry-run] gh pr merge 123
```

Use this to verify destructive operations before executing them.

#### Pager Behavior

LIST verbs automatically pipe through a pager when stdout is a TTY. The pager is:

1. `$PAGER` environment variable (if set)
2. `less -FRSX` (default fallback)

If stdout is not a TTY (e.g., piped to another command), paging is disabled automatically.

#### API Fallback

When a forge CLI tool does not support an operation natively, gitctl falls back to raw REST API calls:

1. Looks up the operation in an internal fallback table mapping resource kind + verb to HTTP method + endpoint
2. Expands template variables (`{owner}`, `{repo}`, `{number}`, `{mirror_id}`) from context
3. For PATCH/POST without an explicit `--body`, auto-builds a JSON body from the provided parameters
4. With `--verbose` or `--dry-run`, prints a note: `note: <kind> <verb> unsupported by CLI, falling back to API: <METHOD> <endpoint>`

This means operations like `mirror sync` or `repo star` work even if the underlying CLI tool has no direct command for them.

#### Signal Handling

SIGINT (Ctrl+C) and SIGTERM trigger graceful interruption. The exit code is `128 + signal number` (e.g., 130 for SIGINT).

#### Error Codes

gitctl uses a structured error domain (`GCTL_ERROR`) with these codes:

| Error | Meaning |
|-------|---------|
| `CONFIG_PARSE` | Failed to parse the YAML config file |
| `CONFIG_INVALID` | A config value is invalid |
| `MODULE_LOAD` | Failed to load a forge backend `.so` module |
| `MODULE_SYMBOL` | Module missing required `gctl_module_register()` symbol |
| `FORGE_UNAVAILABLE` | Required CLI tool not found in `$PATH` |
| `FORGE_UNSUPPORTED` | Operation not supported by this forge backend |
| `FORGE_DETECT` | Could not auto-detect forge type from remote URL |
| `EXECUTOR_SPAWN` | Failed to spawn subprocess |
| `EXECUTOR_TIMEOUT` | Subprocess timed out (default: 30 seconds) |
| `EXECUTOR_FAILED` | Subprocess exited with non-zero status |
| `PARSE_OUTPUT` | Failed to parse forge CLI output |
| `INVALID_ARGS` | Invalid command-line arguments |
| `NO_REPO` | Not inside a git repository |
| `NO_REMOTE` | No git remote configured |

Errors are printed to stderr with an `error:` prefix. When the forge CLI tool is missing, gitctl also prints install instructions.

## Output Format

gitctl produces output in the format specified by `--output` / `-o`:

- **table** (default): Human-readable columnar output with header alignment, auto-paged on TTY
- **json**: Compact JSON -- array for `list` verbs, single object for `get` verbs
- **yaml**: YAML serialization -- list for `list` verbs, mapping for `get` verbs
- **csv**: Comma-separated values with header row (primarily for `list` verbs)

For non-list/get verbs (create, close, merge, etc.), raw stdout from the underlying forge CLI is printed directly.

In dry-run mode, no output is produced (the command is only printed to stderr).

## Examples

### Daily PR workflow

```bash
# See what's open
gitctl pr list

# Review a specific PR
gitctl pr get 42
gitctl pr diff 42

# Check out locally, test, then merge
gitctl pr checkout 42
# ... run tests ...
gitctl pr merge 42
```

### Cross-forge scripting

```bash
# List all open issues as JSON for processing
gitctl -o json issue list | yq '.[] | .title'

# Force GitLab even if origin points to GitHub
gitctl -f gitlab -R myorg/myrepo pr list

# Use environment variables in a script
export GITCTL_FORGE=gitlab
export GITCTL_OUTPUT=json
gitctl pr list --limit 100
```

### Using aliases for speed

```bash
# With default aliases in config:
gitctl prl                    # pr list
gitctl prc --title "Feature"  # pr create --title "Feature"
gitctl il --state closed      # issue list --state closed
gitctl ic --title "Bug"       # issue create --title "Bug"
```

### Previewing destructive operations

```bash
# Dry-run bypasses the --yes requirement
gitctl --dry-run repo delete myproject
gitctl --dry-run pr merge 123
gitctl --dry-run release delete v0.1.0

# Without dry-run, destructive operations require --yes
gitctl repo delete myproject --yes
gitctl release delete v0.1.0 --yes
gitctl mirror remove 42 --yes
```

### Raw API access

```bash
# Get repo info as YAML
gitctl -o yaml api GET /repos/{owner}/{repo}

# Create an issue with a JSON body
gitctl api POST /repos/{owner}/{repo}/issues \
    --body '{"title":"Created via API","labels":["automated"]}'

# Star a repo via API fallback
gitctl repo star
```

### Self-hosted GitLab

```yaml
# ~/.config/gitctl/config.yaml
forges:
  gitlab:
    hosts:
      - gitlab.com
      - gitlab.mycompany.com
    cli: glab
```

```bash
# Now auto-detects gitlab.mycompany.com remotes as GitLab
cd /path/to/internal-repo
gitctl pr list    # uses glab automatically
```

## Constraints

- **All destructive gitctl commands** (`repo delete`, `release delete`, `label delete`, `key remove`, `webhook delete`, `mirror remove`) require the `--yes` / `-y` flag. Without it, gitctl prints a warning and exits with error code 1. `--dry-run` bypasses the `--yes` requirement. Always confirm with the user before passing `--yes`
- gitctl requires an authenticated forge CLI tool -- if `gh`/`glab`/`fj`/`tea` is not authenticated, commands will fail with the underlying tool's auth error
- The `commit` command uses local git directly and does not go through the forge backend
- The `status` and `completion` commands do not follow the noun-verb pattern
- Aliases are expanded once (no recursive alias expansion)
- The subprocess timeout is 30 seconds by default -- long-running API calls may time out
