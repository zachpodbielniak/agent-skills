### 4. Generate Makefile

This file defines source lists, includes the other two, and provides high-level targets.

```makefile
# ============================================================================
# Makefile — {project}
# ============================================================================

include config.mk

# ---- Source files (explicit list, NOT wildcard) ----

LIB_SRCS := \
	src/core/{project}-app.c \
	src/core/{project}-config.c \
	src/interfaces/{project}-runnable.c

MAIN_SRC := src/main.c

# ---- Object file mapping ----

LIB_OBJS  := $(patsubst src/%.c,$(OBJDIR)/%.o,$(LIB_SRCS))
MAIN_OBJ  := $(OBJDIR)/main.o

# ---- Public headers (for installation and GIR) ----

PUBLIC_HEADERS := \
	src/{project}.h \
	src/core/{project}-app.h \
	src/core/{project}-config.h \
	src/interfaces/{project}-runnable.h

# ---- Test sources ----

ifeq ($(BUILD_TESTS),1)
TEST_SRCS := \
	tests/test-app.c \
	tests/test-config.c

TEST_BINS := $(patsubst tests/%.c,$(OUTDIR)/%,$(TEST_SRCS))
endif

# ---- Module directories ----

ifeq ($(BUILD_MODULES),1)
MODULE_DIRS := $(wildcard modules/*)
endif

# ---- All dependency files ----

ALL_DEPS := $(LIB_OBJS:.o=.d) $(MAIN_OBJ:.o=.d)

# ---- Include generic rules ----

include rules.mk

# ---- High-level targets ----

.PHONY: all lib $(PROJECT_NAME) modules test check-deps help

all: lib $(PROJECT_NAME)
ifeq ($(BUILD_MODULES),1)
all: modules
endif

lib: src/{project}-version.h $(LIB_STATIC) $(LIB_SHARED_FULL) $(OUTDIR)/$(LIB_NAME).pc

$(PROJECT_NAME): lib $(OUTDIR)/$(PROJECT_NAME)

$(OUTDIR)/$(PROJECT_NAME): $(MAIN_OBJ) $(LIB_SHARED_FULL)
	$(CC) -o $@ $(MAIN_OBJ) -L$(OUTDIR) -l$(LIB_NAME) $(LDFLAGS) -Wl,-rpath,'$$ORIGIN'

# ---- Modules ----

ifeq ($(BUILD_MODULES),1)
modules: lib
	@$(MKDIR_P) $(OUTDIR)/modules
	@for dir in $(MODULE_DIRS); do \
		$(MAKE) -C $$dir \
			OUTDIR=$(abspath $(OUTDIR)/modules) \
			LIBDIR=$(abspath $(OUTDIR)) \
			CC='$(CC)' \
			CFLAGS='$(MODULE_CFLAGS)' \
			LDFLAGS='$(MODULE_LDFLAGS)'; \
	done
endif

# ---- Tests ----

ifeq ($(BUILD_TESTS),1)
TEST_LDFLAGS := -L$(OUTDIR) -l$(LIB_NAME) $(LDFLAGS) -Wl,-rpath,$(OUTDIR)

$(OUTDIR)/test-%: $(OBJDIR)/tests/test-%.o $(LIB_SHARED_FULL)
	$(CC) -o $@ $< $(TEST_LDFLAGS)

# Build and execute through either documented suite target.
.PHONY: tests test
tests: test

test: lib $(TEST_BINS)
	@test -n "$(strip $(TEST_BINS))" || { echo "No test binaries configured" >&2; exit 1; }
	@echo "Running tests..."
	@failures=0; \
	for t in $(TEST_BINS); do \
		echo "  $$(basename $$t)"; \
		LD_LIBRARY_PATH=$(OUTDIR) $$t || failures=$$((failures + 1)); \
	done; \
	if [ $$failures -gt 0 ]; then \
		echo ""; \
		echo "$$failures test suite(s) FAILED"; \
		exit 1; \
	fi; \
	echo ""; \
	echo "All tests passed."
endif

# ---- Dependency tracking ----

SKIP_DEP_CHECK := clean clean-all help
ifeq ($(filter $(SKIP_DEP_CHECK),$(MAKECMDGOALS)),)
-include $(ALL_DEPS)
endif

# ---- Help ----

help:
	@echo "$(PROJECT_NAME) $(VERSION) — build targets:"
	@echo ""
	@echo "  make              Build library + binary"
	@echo "  make lib          Build library only"
	@echo "  make modules      Build plugin modules"
	@echo "  make test         Build and run tests"
	@echo "  make install      Install to $(PREFIX)"
	@echo "  make uninstall    Remove installed files"
	@echo "  make clean        Remove $(BUILD_TYPE) build"
	@echo "  make clean-all    Remove all builds"
	@echo ""
	@echo "Options:"
	@echo "  DEBUG=1           Debug build (-g -O0)"
	@echo "  ASAN=1            Address sanitizer"
	@echo "  UBSAN=1           Undefined behavior sanitizer"
	@echo "  PREFIX=/path      Installation prefix (default: /usr/local)"
```

**Key conventions:**
- Source files are hardcoded lists (never `wildcard`) for build control
- `include config.mk` first, source lists, then `include rules.mk`
- High-level targets: `all`, `lib`, `$(PROJECT_NAME)`, `modules`, `test`
- Modules invoked via `$(MAKE) -C` with absolute paths for `OUTDIR`, `LIBDIR`, `CFLAGS`, `LDFLAGS`
- Test binaries link against shared library with `-Wl,-rpath,$(OUTDIR)`
- Tests run with `LD_LIBRARY_PATH` set
- Dependency `.d` files conditionally included (skipped during clean)
- Tests count failures and report summary
