### Step 3: Create Directory Structure

Create the base directories. Conditionally add directories based on mode and features.

**All modes:**
```
{project}/
├── src/
│   └── core/
├── tests/
├── docs/
```

**If build mode is `library` or `both`:**
No additional src/ subdirectories needed beyond core/.

**If build mode is `executable` or `both`:**
```
├── src/main.c          (for simple projects)
```

**If module system is enabled:**
```
├── src/interfaces/
├── src/module/
├── modules/
│   └── example/
```

**If config system is enabled:**
```
├── deps/
```

**If data folder is enabled:**
```
├── data/
│   └── examples/
```

**If examples directory is enabled (library projects):**
```
├── examples/
```

**If container support is enabled:**
```
├── container/
```

Run:
```bash
mkdir -p {project}/src/core {project}/tests {project}/docs
# Add conditional directories as needed per the above
```

---
