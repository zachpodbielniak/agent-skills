---
name: skill-port-to-crispy
description: >
  Port Python scripts to crispy C with GLib/GObject conventions. Use for "port to C", "GLib C script", creating crispy scripts, or refactoring existing crispy code.
---

# Skill: Port to Crispy

Port Python scripts to single-file crispy C scripts using GLib/GObject conventions. Crispy compiles and caches `.c` files on the fly — scripts execute like Python but run as native C. This skill covers the complete translation from Python idioms to GLib equivalents, including type mapping, pattern mapping, memory management, and common gotchas. Derived from porting 10,000+ line Python CLI tools to crispy C.

## When to Use

- Asked to port, convert, rewrite, or translate a Python script to C
- Creating a new crispy C script from scratch
- The user mentions "crispy", "C script", "port to C", or "GLib C script"
- Refactoring or extending an existing crispy C file

## Prerequisites

- `crispy` installed and on `$PATH`
- `gcc` compiler
- `pkg-config`
- GLib 2.0 development headers (`glib2-devel` or equivalent)
- Development headers for any additional libraries the script needs (json-glib, libsoup, etc.)

## Instructions

Consult the **Reference** section below for specific translation patterns at each step.

1. **Read the entire Python source.** Identify all imports, dependencies, and external tools used.
2. **Map each Python import to a C library.** Build the `CRISPY_PARAMS` define using `pkg-config` names from the library table in the Reference section.
3. **Write the shebang, params, license header, and includes.**
4. **Port all constants.** Convert Python constants to `#define` and `static const` values. Convert constant lists to sentinel-terminated string arrays.
5. **Port all enum types.** Create `typedef enum` with `_from_string()` converter functions.
6. **Port all `@dataclass` classes to structs** with `_free()` + `G_DEFINE_AUTOPTR_CLEANUP_FUNC`.
7. **Port utility/helper functions** — string manipulation, file I/O, parsing. Use the pattern mapping tables.
8. **Port core logic functions**, converting Python idioms per the type and pattern mapping tables.
9. **Port each command handler**, adding `GOptionContext` + `GOptionEntry` argument parsing.
10. **Build the dispatch table** (sentinel-terminated).
11. **Write `main()`** with two-pass argument parsing (global flags first, then subcommand).
12. **Review every allocation** — ensure each has a free path via `g_autoptr`, `g_autofree`, or explicit `g_free()`.
13. **Create the bash wrapper script** (no file extension) that `exec`s the `.c` file.
14. **Test:** `crispy path/to/script.c --help` — verify it compiles and runs.

## Reference


### What is Crispy

Read [what-is-crispy.md](references/what-is-crispy.md) when performing this step or using this feature; it contains the complete guidance and examples.

### File Structure (Section Order)

Read [file-structure-section-order.md](references/file-structure-section-order.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Code Style

Read [code-style.md](references/code-style.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Type Mapping

Read [type-mapping.md](references/type-mapping.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Pattern Mapping


#### Strings

Read [strings.md](references/strings.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Collections

Read [collections.md](references/collections.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### File I/O

Read [file-i-o.md](references/file-i-o.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Error Handling

Read [error-handling.md](references/error-handling.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Argument Parsing

Read [argument-parsing.md](references/argument-parsing.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### JSON (json-glib)

Read [json-json-glib.md](references/json-json-glib.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### YAML (yaml-glib)

Read [yaml-yaml-glib.md](references/yaml-yaml-glib.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### HTTP Server (libsoup)

Read [http-server-libsoup.md](references/http-server-libsoup.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Subprocess

Read [subprocess.md](references/subprocess.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Async / Event Loop

Read [async-event-loop.md](references/async-event-loop.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Color Output

Read [color-output.md](references/color-output.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Memory Management


#### Rules

Read [rules.md](references/rules.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Struct Lifecycle Pattern

Read [struct-lifecycle-pattern.md](references/struct-lifecycle-pattern.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Cleanup Reference

Read [cleanup-reference.md](references/cleanup-reference.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Reusable Patterns


#### Subcommand Dispatch Table

Read [subcommand-dispatch-table.md](references/subcommand-dispatch-table.md) when performing this step or using this feature; it contains the complete guidance and examples.

#### Registry / Lookup Pattern

Read [registry-lookup-pattern.md](references/registry-lookup-pattern.md) when performing this step or using this feature; it contains the complete guidance and examples.

### Common Gotchas

Read [common-gotchas.md](references/common-gotchas.md) when performing this step or using this feature; it contains the complete guidance and examples.

## Output Format

The skill produces two files in the same directory:

- **`<tool_name>.c`** — single-file crispy C script with `#!/usr/bin/env crispy` shebang and `CRISPY_PARAMS` define. Contains all code (no separate headers).
- **`<tool_name>`** — bash wrapper script (no file extension) that `exec`s the `.c` file:
  ```bash
  #!/bin/bash
  exec "$(dirname "$(realpath "$0")")/<tool_name>.c" "$@"
  ```

## Examples

### Example: Porting a simple file-counting CLI

**Input:** A Python script that counts files in a directory by extension.

```python
#!/usr/bin/env python3
"""Count files in a directory grouped by extension."""

import sys
import os
from pathlib import Path
from collections import Counter


def count_by_extension(directory: str) -> dict[str, int]:
    counts: Counter = Counter()
    for entry in os.listdir(directory):
        p = Path(directory) / entry
        if p.is_file():
            ext = p.suffix if p.suffix else "(none)"
            counts[ext] += 1
    return dict(counts)


def main() -> int:
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <directory>", file=sys.stderr)
        return 1

    directory = sys.argv[1]
    if not os.path.isdir(directory):
        print(f"Error: {directory} is not a directory", file=sys.stderr)
        return 1

    counts = count_by_extension(directory)
    for ext, count in sorted(counts.items()):
        print(f"  {ext:12s} {count}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

**Result:** `ext_count.c`

```c
#!/usr/bin/env crispy
#define CRISPY_PARAMS "$(pkg-config --cflags --libs glib-2.0) -Wno-unused-function"

/*
 * ext_count.c — Count files in a directory grouped by extension.
 * License: AGPLv3
 */

#include <glib.h>

/* === Constants === */

#define EXIT_SUCCESS_CODE (0)
#define EXIT_USAGE_ERROR  (1)

/**
 * count_by_extension:
 * @directory: path to the directory to scan
 *
 * Counts files grouped by their extension. Files with no extension
 * are grouped under "(none)".
 *
 * Returns: (transfer full): a hash table mapping extension strings to counts
 */
static GHashTable *
count_by_extension (const gchar *directory)
{
	GHashTable *counts;
	GDir *dir;
	const gchar *name;
	g_autoptr(GError) err = NULL;

	counts = g_hash_table_new_full (g_str_hash, g_str_equal, g_free, NULL);

	dir = g_dir_open (directory, 0, &err);
	if (!dir)
	{
		g_printerr ("Error: %s\n", err->message);
		return counts;
	}

	while ((name = g_dir_read_name (dir)) != NULL)
	{
		g_autofree gchar *path = g_build_filename (directory, name, NULL);

		if (!g_file_test (path, G_FILE_TEST_IS_REGULAR))
			continue;

		/* Find extension */
		const gchar *dot = strrchr (name, '.');
		const gchar *ext = dot ? dot : "(none)";

		gpointer val = g_hash_table_lookup (counts, ext);
		gint count = GPOINTER_TO_INT (val) + 1;
		g_hash_table_insert (counts, g_strdup (ext), GINT_TO_POINTER (count));
	}

	g_dir_close (dir);
	return counts;
}

/**
 * print_counts:
 * @counts: hash table of extension -> count
 *
 * Prints each extension and its count, sorted alphabetically.
 */
static void
print_counts (GHashTable *counts)
{
	GPtrArray *keys;
	GHashTableIter iter;
	gpointer key, val;
	guint i;

	keys = g_ptr_array_new ();
	g_hash_table_iter_init (&iter, counts);
	while (g_hash_table_iter_next (&iter, &key, NULL))
		g_ptr_array_add (keys, key);

	g_ptr_array_sort (keys, (GCompareFunc) g_ascii_strcasecmp);

	for (i = 0; i < keys->len; i++)
	{
		const gchar *ext = g_ptr_array_index (keys, i);
		val = g_hash_table_lookup (counts, ext);
		g_print ("  %-12s %d\n", ext, GPOINTER_TO_INT (val));
	}

	g_ptr_array_free (keys, TRUE);
}

gint
main (gint   argc,
      gchar *argv[])
{
	const gchar *directory;
	GHashTable *counts;

	if (argc != 2)
	{
		g_printerr ("Usage: %s <directory>\n", argv[0]);
		return EXIT_USAGE_ERROR;
	}

	directory = argv[1];
	if (!g_file_test (directory, G_FILE_TEST_IS_DIR))
	{
		g_printerr ("Error: %s is not a directory\n", directory);
		return EXIT_USAGE_ERROR;
	}

	counts = count_by_extension (directory);
	print_counts (counts);
	g_hash_table_destroy (counts);

	return EXIT_SUCCESS_CODE;
}
```

And the bash wrapper `ext_count`:

```bash
#!/bin/bash
exec "$(dirname "$(realpath "$0")")/ext_count.c" "$@"
```

## Constraints

- Comments: `/* */` only — never `//`
- Standard: `gnu89` only — no C99/C11 features
- Types: GLib types only (`gint`, `gboolean`, `gint64`) — never raw `int`, `bool`, `long`
- Strings: `g_strcmp0()` for comparison — never `==`
- Memory: every allocation must have a free path via `g_autoptr`, `g_autofree`, or explicit `g_free()`
- Arrays: every sentinel-terminated array must end with `{ NULL }`
- Single file: all code lives in one `.c` file — no separate headers or compilation units
