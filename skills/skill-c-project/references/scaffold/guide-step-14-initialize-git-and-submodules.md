### Step 14: Initialize Git and submodules

Initialize Git only for a new project that is not already in a repository; preserve the current worktree and branch for existing projects. Add only the dependencies selected for the design. Inspect the current upstream URL and expected revision rather than blindly adopting example URLs.

```bash
git init -b master
git submodule update --init --recursive
```

The second command initializes dependencies already declared by the project. Add a new submodule only when that dependency is needed. Use Conventional Commit messages when commits are authorized. A supplied remote URL can configure `origin`; publishing and other remote mutations follow the user's actual authorization.

The scaffold is release `v0.0.1` (`config.mk` starts at `0.0.1`). When the initial commit is authorized, make it only after `make clean all` and `make tests` pass with zero warnings, then tag it as the generated `AGENTS.md` Versioning section requires:

```bash
git commit -m 'feat: initial {project} scaffold (v0.0.1)'
git tag -a v0.0.1 -m 'v0.0.1'
```

With an `origin` configured and pushing authorized, push the branch with its tag (`git push origin master v0.0.1`). Without a remote, the tag stays local and is pushed with the first push.
