#### `mirror` -- Repository Mirrors

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `mirror list` | List push mirrors |
| `get` | `mirror get <mirror_id>` | View mirror details |
| `add` | `mirror add [flags]` | Create a push mirror |
| `remove` | `mirror remove <mirror_id> --yes` | Delete a mirror (requires `--yes`) |
| `sync` | `mirror sync [flags]` | Trigger mirror synchronization |

**Remove flags:**

| Flag | Short | Description |
|------|-------|-------------|
| `--yes` | `-y` | Confirm removal (required for destructive operation) |

```bash
gitctl mirror list                          # List mirrors
gitctl mirror get 42                        # View mirror #42
gitctl mirror add --push-url https://github.com/user/repo.git
gitctl mirror sync                          # Trigger sync
gitctl mirror remove 42 --yes               # Delete mirror (--yes required)
```

---
