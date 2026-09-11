#### `docs/building.md`

````markdown
# Building

## Prerequisites

Install build dependencies:

```bash
make install-deps
```

## Quick Start

```bash
make                    # Release build
make DEBUG=1            # Debug build
make test               # Run tests
make install PREFIX=/usr/local
```

## Build Options

| Option | Default | Description |
|--------|---------|-------------|
| `DEBUG=1` | 0 | Debug build with symbols |
| `ASAN=1` | 0 | AddressSanitizer |
| `UBSAN=1` | 0 | UndefinedBehaviorSanitizer |
| `BUILD_GIR=1` | 0 | GObject Introspection |
| `PREFIX=path` | `/usr/local` | Installation prefix |
````

---
