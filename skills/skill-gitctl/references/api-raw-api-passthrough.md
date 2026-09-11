#### `api` -- Raw API Passthrough

The `api` command does **not** follow the noun-verb pattern. It passes a raw HTTP method and endpoint directly to the forge CLI's API interface.

```
gitctl api <METHOD> <endpoint> [--body JSON]
```

Template variables `{owner}` and `{repo}` are expanded from the current forge context.

```bash
gitctl api GET /repos/{owner}/{repo}                 # Repo info
gitctl api GET /repos/{owner}/{repo}/pulls            # List PRs via API
gitctl api POST /repos/{owner}/{repo}/issues \
    --body '{"title":"Bug","body":"Details"}'          # Create issue
gitctl -o json api GET /user                          # Authenticated user
gitctl api PATCH /repos/{owner}/{repo} \
    --body '{"description":"Updated"}'                 # Edit repo
```

---
