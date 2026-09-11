#### `issue` -- Issues

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `issue list [flags]` | List issues |
| `get` | `issue get <number>` | View a single issue |
| `create` | `issue create [flags]` | Create a new issue |
| `edit` | `issue edit <number>` | Edit an issue |
| `close` | `issue close <number>` | Close an issue |
| `reopen` | `issue reopen <number>` | Reopen a closed issue |
| `comment` | `issue comment <number> [flags]` | Comment on an issue |
| `browse` | `issue browse <number>` | Open issue in browser |

**List flags:**

| Flag | Description | Default |
|------|-------------|---------|
| `--state STATE` | `open`, `closed`, `all` | `open` |
| `--limit N` | Maximum results | 30 |
| `--labels LABELS` | Comma-separated labels | |
| `--author USER` | Filter by author | |

**Create flags:**

| Flag | Description |
|------|-------------|
| `--title TEXT` | Issue title |
| `--body TEXT` | Issue body/description |
| `--labels LABELS` | Comma-separated labels |
| `--assignee USER` | Assign to user |

```bash
gitctl issue list                           # List open issues
gitctl issue list --state closed            # List closed issues
gitctl issue list --labels bug,urgent       # Filter by labels
gitctl issue get 42                         # View issue #42
gitctl issue create --title "Bug report"    # Create issue
gitctl issue create --title "Fix" --labels bug --assignee user
gitctl issue close 42                       # Close issue
gitctl issue comment 42 --body "Fixed"      # Comment
gitctl issue browse 42                      # Open in browser
```

---
