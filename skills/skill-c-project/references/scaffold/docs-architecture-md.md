#### `docs/architecture.org`

Write org-mode documentation with the project title, description, authors, categories, created/updated timestamps, and version headers. Describe the selected library/executable mode, public API boundary, object ownership and lifecycle, and the actual source directories. Explain how clients call the library and how the owning main context is selected when embedding is supported.

Include only enabled modules, configuration, data, and dependency directories. For example, a library-plus-CLI project documents `src/` as reusable behavior, its CLI entrypoint as argument parsing/dispatch, `tests/` as the hermetic suite, and `build/debug`/`build/release` as generated output. Do not invent subsystems to fill a template.
