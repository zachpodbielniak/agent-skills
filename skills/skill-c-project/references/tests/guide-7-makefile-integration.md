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
# Compile the suite independently of executing it.
.PHONY: tests
tests: lib $(TEST_BINS)

test: lib $(TEST_BINS)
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
