### 2. Generate config.mk

This file contains ALL project configuration: version, paths, compiler flags, dependency detection, and build options.

```makefile
# ============================================================================
# config.mk — Project configuration for {project}
# ============================================================================

# Version
VERSION_MAJOR := 0
VERSION_MINOR := 1
VERSION_MICRO := 0
VERSION       := $(VERSION_MAJOR).$(VERSION_MINOR).$(VERSION_MICRO)
API_VERSION   := 1.0

# Project identity
PROJECT_NAME := {project}
LIB_NAME     := {project}-$(API_VERSION)

# ---- Installation directories ----

PREFIX     ?= /usr/local
BINDIR     := $(PREFIX)/bin
INCLUDEDIR := $(PREFIX)/include
DATADIR    := $(PREFIX)/share

# Auto-detect lib vs lib64
ifeq ($(shell [ -d /usr/lib64 ] && echo yes),yes)
LIBDIR := $(PREFIX)/lib64
else
LIBDIR := $(PREFIX)/lib
endif

PKGCONFIGDIR := $(LIBDIR)/pkgconfig
MODULEDIR    := $(LIBDIR)/$(PROJECT_NAME)/modules

# ---- Build directories ----

BUILDDIR       := build
DEBUG          ?= 0

ifeq ($(DEBUG),1)
BUILD_TYPE     := debug
else
BUILD_TYPE     := release
endif

OUTDIR         := $(BUILDDIR)/$(BUILD_TYPE)
OBJDIR         := $(OUTDIR)/obj

# ---- Build options ----

ASAN           ?= 0
UBSAN          ?= 0
BUILD_TESTS    ?= 1
BUILD_MODULES  ?= 1
BUILD_GIR      ?= 0

# ---- Compiler setup ----

CC         := gcc
AR         := ar
PKG_CONFIG := pkg-config
INSTALL    := install
MKDIR_P    := mkdir -p

# ---- C standard and warnings ----

CSTD     := -std=gnu89
WARNINGS := -Wall -Wextra -Wno-unused-parameter -Wformat=2 -Wshadow

CFLAGS_BASE := $(CSTD) $(WARNINGS) -fPIC \
	-D$(shell echo $(PROJECT_NAME) | tr '[:lower:]-' '[:upper:]_')_COMPILATION \
	-DVERSION=\"$(VERSION)\"

# ---- Debug vs release ----

ifeq ($(DEBUG),1)
CFLAGS_BUILD := -g -O0 -DDEBUG
else
CFLAGS_BUILD := -O2 -DNDEBUG
endif

# ---- Sanitizers ----

ifeq ($(ASAN),1)
CFLAGS_BUILD += -fsanitize=address -fno-omit-frame-pointer
LDFLAGS      += -fsanitize=address
endif

ifeq ($(UBSAN),1)
CFLAGS_BUILD += -fsanitize=undefined
LDFLAGS      += -fsanitize=undefined
endif

# ---- Dependencies (pkg-config) ----

DEPS_REQUIRED := glib-2.0 gobject-2.0 gio-2.0

DEPS_CFLAGS := $(shell $(PKG_CONFIG) --cflags $(DEPS_REQUIRED))
DEPS_LIBS   := $(shell $(PKG_CONFIG) --libs $(DEPS_REQUIRED))

# ---- Bundled dependencies (if any) ----
# Example:
# YAMLGLIB_DIR    := deps/yaml-glib
# YAMLGLIB_CFLAGS := -I$(YAMLGLIB_DIR)/src
# YAMLGLIB_STATIC := $(YAMLGLIB_DIR)/build/libyaml-glib.a

# ---- Include paths ----

CFLAGS_INC := -Isrc

# ---- Final flags ----

CFLAGS  := $(CFLAGS_BASE) $(CFLAGS_BUILD) $(CFLAGS_INC) $(DEPS_CFLAGS)
LDFLAGS += $(DEPS_LIBS)

# ---- Library output names ----

LIB_STATIC     := $(OUTDIR)/lib$(LIB_NAME).a
LIB_SHARED_FULL := $(OUTDIR)/lib$(LIB_NAME).so.$(VERSION)
LIB_SHARED_MAJOR := $(OUTDIR)/lib$(LIB_NAME).so.$(VERSION_MAJOR)
LIB_SHARED      := $(OUTDIR)/lib$(LIB_NAME).so

LDFLAGS_SHARED := -shared -Wl,-soname,lib$(LIB_NAME).so.$(VERSION_MAJOR)

# ---- Module compilation flags ----

MODULE_CFLAGS := $(CFLAGS) -I$(CURDIR)/src
MODULE_LDFLAGS := -shared -L$(CURDIR)/$(OUTDIR) -l$(LIB_NAME) -Wl,-rpath,'$$ORIGIN/..'

# ---- GObject Introspection ----

ifeq ($(BUILD_GIR),1)
GIR_SCANNER  := g-ir-scanner
GIR_COMPILER := g-ir-compiler
GIR_NAMESPACE := $(shell echo $(PROJECT_NAME) | sed 's/.*/\u&/')
GIR_VERSION   := $(VERSION_MAJOR).$(VERSION_MINOR)
GIRDIR        := $(DATADIR)/gir-1.0
TYPELIBDIR    := $(LIBDIR)/girepository-1.0
endif

# ---- Distro package names (for install-deps target) ----

FEDORA_DEPS := gcc make pkgconf-pkg-config glib2-devel
UBUNTU_DEPS := gcc make pkg-config libglib2.0-dev
ARCH_DEPS   := gcc make pkgconf glib2
```

**Key conventions:**
- `VERSION_MAJOR/MINOR/MICRO` as separate variables, reconstructed into `VERSION`
- Auto-detect `lib` vs `lib64` for LIBDIR
- `DEBUG` flag selects build type (debug/release)
- Sanitizers are opt-in via `ASAN=1` / `UBSAN=1`
- `CFLAGS` composed from Base + Build + Includes + Dependencies
- Module flags use `$(CURDIR)` for absolute paths (needed for out-of-dir builds)
- `-D{PROJECT}_COMPILATION` added automatically (used by header guards)
