### 3. Generate rules.mk

This file contains generic compilation rules, library creation, and installation targets.

```makefile
# ============================================================================
# rules.mk — Generic build rules for {project}
# ============================================================================

# ---- Directory creation ----

$(OBJDIR):
	@$(MKDIR_P) $(OBJDIR)

# ---- Pattern rules (one per source subdirectory) ----

$(OBJDIR)/%.o: src/%.c | $(OBJDIR)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

$(OBJDIR)/core/%.o: src/core/%.c | $(OBJDIR)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

$(OBJDIR)/interfaces/%.o: src/interfaces/%.c | $(OBJDIR)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

$(OBJDIR)/tests/%.o: tests/%.c | $(OBJDIR)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

# ---- Static library ----

$(LIB_STATIC): $(LIB_OBJS)
	@$(MKDIR_P) $(dir $@)
	$(AR) rcs $@ $^

# ---- Shared library ----

$(LIB_SHARED_FULL): $(LIB_OBJS)
	@$(MKDIR_P) $(dir $@)
	$(CC) $(LDFLAGS_SHARED) -o $@ $^ $(LDFLAGS)
	cd $(OUTDIR) && ln -sf $(notdir $(LIB_SHARED_FULL)) $(notdir $(LIB_SHARED_MAJOR))
	cd $(OUTDIR) && ln -sf $(notdir $(LIB_SHARED_FULL)) $(notdir $(LIB_SHARED))

# ---- Generated version header ----

src/{project}-version.h: src/{project}-version.h.in config.mk
	sed -e 's/@VERSION_MAJOR@/$(VERSION_MAJOR)/g' \
	    -e 's/@VERSION_MINOR@/$(VERSION_MINOR)/g' \
	    -e 's/@VERSION_MICRO@/$(VERSION_MICRO)/g' \
	    -e 's/@VERSION@/$(VERSION)/g' \
	    $< > $@

# ---- pkg-config file ----

$(OUTDIR)/$(LIB_NAME).pc: {project}.pc.in config.mk
	@$(MKDIR_P) $(dir $@)
	sed -e 's|@PREFIX@|$(PREFIX)|g' \
	    -e 's|@LIBDIR@|$(LIBDIR)|g' \
	    -e 's|@INCLUDEDIR@|$(INCLUDEDIR)|g' \
	    -e 's|@VERSION@|$(VERSION)|g' \
	    -e 's|@LIB_NAME@|$(LIB_NAME)|g' \
	    -e 's|@DEPS_REQUIRED@|$(DEPS_REQUIRED)|g' \
	    $< > $@

# ---- Installation ----

install-lib: $(LIB_SHARED_FULL) $(LIB_STATIC)
	$(MKDIR_P) $(DESTDIR)$(LIBDIR)
	$(INSTALL) -m 755 $(LIB_SHARED_FULL) $(DESTDIR)$(LIBDIR)/
	cd $(DESTDIR)$(LIBDIR) && ln -sf $(notdir $(LIB_SHARED_FULL)) $(notdir $(LIB_SHARED_MAJOR))
	cd $(DESTDIR)$(LIBDIR) && ln -sf $(notdir $(LIB_SHARED_FULL)) $(notdir $(LIB_SHARED))
	$(INSTALL) -m 644 $(LIB_STATIC) $(DESTDIR)$(LIBDIR)/

install-headers:
	$(MKDIR_P) $(DESTDIR)$(INCLUDEDIR)/$(PROJECT_NAME)-$(API_VERSION)/$(PROJECT_NAME)
	$(INSTALL) -m 644 $(PUBLIC_HEADERS) \
		$(DESTDIR)$(INCLUDEDIR)/$(PROJECT_NAME)-$(API_VERSION)/$(PROJECT_NAME)/

install-pc: $(OUTDIR)/$(LIB_NAME).pc
	$(MKDIR_P) $(DESTDIR)$(PKGCONFIGDIR)
	$(INSTALL) -m 644 $(OUTDIR)/$(LIB_NAME).pc $(DESTDIR)$(PKGCONFIGDIR)/

install-bin: $(OUTDIR)/$(PROJECT_NAME)
	$(MKDIR_P) $(DESTDIR)$(BINDIR)
	$(INSTALL) -m 755 $(OUTDIR)/$(PROJECT_NAME) $(DESTDIR)$(BINDIR)/

install: install-lib install-headers install-pc install-bin

# ---- Uninstall ----

uninstall:
	rm -f $(DESTDIR)$(LIBDIR)/lib$(LIB_NAME).*
	rm -f $(DESTDIR)$(PKGCONFIGDIR)/$(LIB_NAME).pc
	rm -rf $(DESTDIR)$(INCLUDEDIR)/$(PROJECT_NAME)-$(API_VERSION)
	rm -f $(DESTDIR)$(BINDIR)/$(PROJECT_NAME)

# ---- Clean ----

clean:
	rm -rf $(BUILDDIR)/$(BUILD_TYPE)

clean-all:
	rm -rf $(BUILDDIR)

.PHONY: install install-lib install-headers install-pc install-bin uninstall clean clean-all
```

**Key conventions:**
- One pattern rule per source subdirectory (allows per-directory compilation)
- `-MMD -MP` flags generate dependency tracking files
- Static library via `ar rcs`, shared via `gcc -shared -Wl,-soname,...`
- Shared library creates soname and unversioned symlinks
- Version header generated from `.h.in` template via `sed`
- Installation uses `$(DESTDIR)` prefix for packaging
- Clean only removes current build type; `clean-all` removes everything
