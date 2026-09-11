### Both mode + modules + config generates:

```
{project}/
├── src/{project}.h
├── src/{project}-types.h
├── src/{project}-types.c
├── src/{project}-error.h
├── src/{project}-version.h.in
├── src/main.c
├── src/core/{project}-app.h
├── src/core/{project}-app.c
├── src/interfaces/{project}-example-hook.h
├── src/interfaces/{project}-example-hook.c
├── src/module/{project}-module.h
├── src/module/{project}-module.c
├── src/module/{project}-module-manager.h
├── src/module/{project}-module-manager.c
├── modules/example/Makefile
├── modules/example/{project}-example-module.c
├── tests/test-app.c
├── deps/crispy/                (submodule)
├── deps/yaml-glib/             (submodule)
├── data/default-config.yaml
├── data/default-config.c
├── data/examples/.gitkeep
├── docs/00_index.org
├── docs/architecture.org
├── docs/building.org
├── config.mk
├── rules.mk
├── Makefile
├── {project}-{api_version}.pc.in
├── .gitmodules
├── LICENSE
├── README.md
├── CLAUDE.md
└── .gitignore
```

---
