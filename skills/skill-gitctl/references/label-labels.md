#### `label` -- Labels

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `label list` | List labels |
| `create` | `label create <name> [flags]` | Create a label |
| `delete` | `label delete <name> --yes` | Delete a label (requires `--yes`) |

**Create flags:**

| Flag | Description |
|------|-------------|
| `--color COLOR` | Hex color (e.g., `ff0000`) |
| `--description TEXT` | Label description |

**Delete flags:**

| Flag | Short | Description |
|------|-------|-------------|
| `--yes` | `-y` | Confirm deletion (required for destructive operation) |

```bash
gitctl label list                           # List all labels
gitctl label create bug --color ff0000 --description "Bug reports"
gitctl label delete stale --yes             # Delete label (--yes required)
```

---
