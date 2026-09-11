### Step 14: Initialize Git and submodules

Initialize Git only for a new project that is not already in a repository; preserve the current worktree and branch for existing projects. Add only the dependencies selected for the design. Inspect the current upstream URL and expected revision rather than blindly adopting example URLs.

```bash
git init -b master
git submodule update --init --recursive
```

The second command initializes dependencies already declared by the project. Add a new submodule only when that dependency is needed. Use Conventional Commit messages when commits are authorized. A supplied remote URL can configure `origin`; publishing and other remote mutations follow the user's actual authorization.
