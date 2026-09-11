#### `ci` -- CI Pipelines / Workflow Runs

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `ci list [flags]` | List CI runs |
| `get` | `ci get <number>` | View run details |
| `log` | `ci log <number>` | View run logs |
| `browse` | `ci browse [number]` | Open CI run in browser |

**List flags:**

| Flag | Description | Default |
|------|-------------|---------|
| `--limit N` | Maximum results | 30 |

```bash
gitctl ci list                              # List recent CI runs
gitctl ci get 456                           # View run #456
gitctl ci log 456                           # View logs for run #456
gitctl ci browse                            # Open CI in browser
```

---
