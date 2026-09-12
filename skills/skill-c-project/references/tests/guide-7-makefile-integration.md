### 7. Makefile Integration

Add to the project's `Makefile`:

```makefile
# Test sources
TEST_SRCS := \
	tests/test-parser.c \
	tests/test-shell.c \
	tests/test-my-type.c

TEST_BINS := $(patsubst tests/%.c,$(OUTDIR)/%,$(TEST_SRCS))

# Test compilation rule
$(OUTDIR)/test-%: $(OBJDIR)/tests/test-%.o $(OUTDIR)/$(LIB_SHARED_FULL)
	$(CC) -o $@ $< $(TEST_LDFLAGS)

# Test LDFLAGS
TEST_LDFLAGS := -L$(OUTDIR) -l$(LIB_NAME) $(LDFLAGS) -Wl,-rpath,$(OUTDIR)

# Run all tests
# Build and execute through either documented suite target.
.PHONY: tests test
tests: test

test: lib $(TEST_BINS)
	@test -n "$(strip $(TEST_BINS))" || { echo "No test binaries configured" >&2; exit 1; }
	@echo "Running tests..."
	@failures=0; \
	for test in $(TEST_BINS); do \
		echo "  $$test"; \
		LD_LIBRARY_PATH=$(OUTDIR) $$test || failures=$$((failures + 1)); \
	done; \
	if [ $$failures -gt 0 ]; then \
		echo "$$failures test suite(s) failed"; \
		exit 1; \
	fi

.PHONY: test
```
