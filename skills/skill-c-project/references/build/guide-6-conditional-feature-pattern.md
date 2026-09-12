### 6. Conditional Feature Pattern

For optional dependencies (e.g., Wayland support, MCP integration):

```makefile
# In config.mk:
BUILD_WAYLAND ?= 0

ifeq ($(BUILD_WAYLAND),1)
WAYLAND_DEPS := wayland-client wayland-cursor xkbcommon
WAYLAND_CHECK := $(shell $(PKG_CONFIG) --exists $(WAYLAND_DEPS) 2>/dev/null && echo yes)
ifeq ($(WAYLAND_CHECK),yes)
WAYLAND_AVAILABLE := 1
CFLAGS_BASE += -DHAVE_WAYLAND=1
DEPS_CFLAGS += $(shell $(PKG_CONFIG) --cflags $(WAYLAND_DEPS))
DEPS_LIBS   += $(shell $(PKG_CONFIG) --libs $(WAYLAND_DEPS))
else
$(error BUILD_WAYLAND=1 requested but required modules are missing: $(WAYLAND_DEPS))
endif
endif

# In Makefile:
ifeq ($(WAYLAND_AVAILABLE),1)
LIB_SRCS += \
	src/wayland/wl-window.c \
	src/wayland/wl-seat.c
endif
```
