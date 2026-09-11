#### `webhook` -- Webhooks

| Verb | Usage | Description |
|------|-------|-------------|
| `list` | `webhook list` | List webhooks |
| `get` | `webhook get <id>` | View webhook details |
| `create` | `webhook create [flags]` | Create a webhook |
| `delete` | `webhook delete <id> --yes` | Delete a webhook (requires `--yes`) |

**Create flags:**

| Flag | Description |
|------|-------------|
| `--url URL` | Webhook delivery URL |
| `--events EVENTS` | Comma-separated event types |

**Delete flags:**

| Flag | Short | Description |
|------|-------|-------------|
| `--yes` | `-y` | Confirm deletion (required for destructive operation) |

```bash
gitctl webhook list                         # List webhooks
gitctl webhook get 5                        # View webhook #5
gitctl webhook create --url https://example.com/hook --events push,pr
gitctl webhook delete 5 --yes               # Delete webhook (--yes required)
```

---
