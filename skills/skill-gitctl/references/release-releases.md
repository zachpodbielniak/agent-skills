#### `release` -- Releases

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `release list` | List releases |
| `get` | `release get <tag>` | View a release |
| `create` | `release create <tag> [flags]` | Create a release |
| `delete` | `release delete <tag> --yes` | Delete a release (requires `--yes`) |

**Create flags:**

| Flag | Description |
|------|-------------|
| `--title TEXT` | Release title |
| `--body TEXT` | Release notes |
| `--draft` | Create as draft |
| `--prerelease` | Mark as pre-release |

**Delete flags:**

| Flag | Short | Description |
|------|-------|-------------|
| `--yes` | `-y` | Confirm deletion (required for destructive operation) |

```bash
gitctl release list                         # List releases
gitctl release get v1.0.0                   # View release
gitctl release create v1.0.0 --title "1.0"  # Create release
gitctl release create v2.0.0-rc1 --prerelease --title "2.0 RC1"
gitctl release delete v0.9.0 --yes          # Delete release (--yes required)
```

---
