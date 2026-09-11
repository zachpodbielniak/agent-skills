#### `repo` -- Repositories

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `repo list [flags]` | List your repositories |
| `get` | `repo get [name]` | View repository details (default: current repo) |
| `create` | `repo create <name> [flags]` | Create a new repository |
| `edit` | `repo edit [flags]` | Edit repository settings |
| `fork` | `repo fork [owner/repo]` | Fork a repository |
| `clone` | `repo clone <owner/repo>` | Clone a repository |
| `delete` | `repo delete <name> --yes` | Delete a repository (requires `--yes`) |
| `browse` | `repo browse` | Open repo in browser |
| `star` | `repo star` | Star/favourite the repository |
| `unstar` | `repo unstar` | Remove star from repository |
| `migrate` | `repo migrate [flags]` | Migrate repo to another forge |

**List flags:**

| Flag | Description | Default |
|------|-------------|---------|
| `--limit N` | Maximum results | 30 |
| `--visibility VIS` | `public`, `private`, `all` | |

**Create flags:**

| Flag | Description |
|------|-------------|
| `--private` | Create as private |
| `--description TEXT` | Repository description |

**Delete flags:**

| Flag | Short | Description |
|------|-------|-------------|
| `--yes` | `-y` | Confirm deletion (required for destructive operation) |

**Migrate flags:**

| Flag | Short | Description | Default |
|------|-------|-------------|---------|
| `--to FORGE` | | Target forge: `github`, `gitlab`, `forgejo`, `gitea` | (required) |
| `--owner OWNER` | `-o` | Owner/org on the target forge | same as source URL owner |
| `--mirror-to` | | Create destination repo and add push mirror from source | |
| `--mirror-back` | | Add push mirror on target pointing back to source (skips repo creation) | |

**Migrate behavior:**
- The source URL is the current repo's remote (or `--repo` override)
- By default, the migrated repo is created under the same owner as the source URL. Use `--owner` to override
- `--mirror-to` creates the destination repo on the target forge, then configures a push mirror from the source forge to push to it
- `--mirror-back` skips destination repo creation (the source repo already exists) and directly adds a push mirror API call on the target forge pointing back to the source. It auto-detects the source forge token from environment variables (`GITHUB_TOKEN`, `GITLAB_TOKEN`, `FORGEJO_TOKEN`, `GITEA_TOKEN`)
- `--dry-run` bypasses the `--yes` requirement on delete operations

```bash
gitctl repo list                            # List your repos
gitctl repo list --visibility private       # Only private repos
gitctl repo get                             # Current repo details
gitctl repo create myproject --private      # Create private repo
gitctl repo fork user/project               # Fork a repo
gitctl repo clone user/project              # Clone a repo
gitctl repo browse                          # Open in browser
gitctl repo star                            # Star current repo
gitctl repo delete myproject --yes          # Delete (--yes required)
gitctl repo delete myproject                # ERROR: missing --yes flag

# Migrate repo to another forge
gitctl repo migrate --to forgejo            # Migrate (owner from source URL)
gitctl repo migrate --to forgejo --owner other-org  # Override destination owner
gitctl repo migrate --to forgejo --mirror-to        # Create + set up push mirror
gitctl repo migrate --to forgejo --mirror-back      # Push mirror back (no repo creation)
```

---
