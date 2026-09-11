### Build System
- Follow the target's source-discovery convention; explicit source lists and deliberate test wildcards are both valid. Verify the new file reaches a real build target.
- Always use `$(DESTDIR)` prefix in installation targets
- Always auto-detect lib vs lib64 for LIBDIR
- Always use `Containerfile` (not `Dockerfile`), `podman` (not `docker`)
- Never include the generated `{project}-version.h` in the repo — only the `.h.in` template
- Git submodules always go in `deps/`
- Module entry point is always `G_MODULE_EXPORT GType {prefix}_module_register(void)`
- Always include `--version` and `--license` CLI options for executables
- Always include `-h`/`--help` (automatic via GOptionContext)
