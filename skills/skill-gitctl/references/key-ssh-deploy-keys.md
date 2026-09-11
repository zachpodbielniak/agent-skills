#### `key` -- SSH / Deploy Keys

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `key list` | List SSH/deploy keys |
| `add` | `key add [flags]` | Add a key |
| `remove` | `key remove <key_id> --yes` | Remove a key (requires `--yes`) |

**Add flags:**

| Flag | Description |
|------|-------------|
| `--title TEXT` | Key title/label |
| `--key TEXT` | Public key content |

**Remove flags:**

| Flag | Short | Description |
|------|-------|-------------|
| `--yes` | `-y` | Confirm removal (required for destructive operation) |

```bash
gitctl key list                             # List keys
gitctl key add --title "CI" --key "ssh-ed25519 AAAA..."
gitctl key remove 42 --yes                  # Remove key #42 (--yes required)
```

---
