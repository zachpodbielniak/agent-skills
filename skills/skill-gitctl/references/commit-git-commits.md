#### `commit` -- Git Commits

Uses local git directly, not the forge backend.

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `commit list [flags]` | List commits |
| `get` | `commit get <hash>` | View commit details |

**List flags:**

| Flag | Description | Default |
|------|-------------|---------|
| `--limit N` | Maximum results | 30 |

```bash
gitctl commit list                          # List recent commits
gitctl commit list --limit 10               # Last 10 commits
gitctl commit get abc123f                   # View specific commit
```

---
