#### `pr` -- Pull Requests

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `pr list [flags]` | List pull requests |
| `get` | `pr get <number>` | View a single PR |
| `create` | `pr create [flags]` | Create a new PR |
| `edit` | `pr edit <number>` | Edit an existing PR |
| `close` | `pr close <number>` | Close a PR |
| `reopen` | `pr reopen <number>` | Reopen a closed PR |
| `merge` | `pr merge <number>` | Merge a PR |
| `checkout` | `pr checkout <number>` | Check out PR branch locally |
| `comment` | `pr comment <number> [flags]` | Comment on a PR |
| `review` | `pr review <number>` | Review a PR |
| `browse` | `pr browse <number>` | Open PR in web browser |
| `diff` | `pr diff <number>` | View PR diff |

**List flags:**

| Flag | Description | Default |
|------|-------------|---------|
| `--state STATE` | `open`, `closed`, `merged`, `all` | `open` |
| `--limit N` | Maximum results | 30 |
| `--author USER` | Filter by author | |

**Create flags:**

| Flag | Description | Default |
|------|-------------|---------|
| `--title TEXT` | PR title | |
| `--body TEXT` | PR body/description | |
| `--base BRANCH` | Target branch | repo default branch |
| `--head BRANCH` | Source branch | current branch |
| `--draft` | Create as draft | false |

**Comment flags:**

| Flag | Description |
|------|-------------|
| `--body TEXT` | Comment text |

```bash
gitctl pr list                              # List open PRs
gitctl pr list --state all --limit 50       # All PRs, max 50
gitctl pr get 123                           # View PR #123
gitctl pr create --title "Add feature"      # Create PR
gitctl pr create --title "WIP" --draft      # Create draft PR
gitctl pr merge 123                         # Merge PR #123
gitctl pr checkout 42                       # Check out PR #42 locally
gitctl pr comment 123 --body "LGTM"         # Comment on PR
gitctl pr browse 123                        # Open in browser
gitctl pr diff 123                          # View diff
gitctl --dry-run pr merge 123               # Preview merge command
gitctl -o json pr list                      # JSON output
```

---
