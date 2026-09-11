### 5. Module Makefile Template

For plugin modules that get built as shared objects:

```makefile
# modules/{module-name}/Makefile

MODULE_NAME := {module-name}
MODULE_SRC  := {module-name}-module.c

CC      ?= gcc
CFLAGS  ?= -std=gnu89 -Wall -Wextra -fPIC
LDFLAGS ?= -shared
OUTDIR  ?= .

.PHONY: all clean

all: $(OUTDIR)/$(MODULE_NAME).so

$(OUTDIR)/$(MODULE_NAME).so: $(MODULE_SRC)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

clean:
	rm -f $(OUTDIR)/$(MODULE_NAME).so
```
