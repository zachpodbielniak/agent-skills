#### 7e. Version Header Template — `src/{project}-version.h.in`

```c
/*
 * {project}-version.h.in - Version Information Template
 *
 * Copyright (C) {year}
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * This file is processed by the build system to generate {project}-version.h
 */

#ifndef {PREFIX}_VERSION_H
#define {PREFIX}_VERSION_H

#if !defined({PREFIX}_INSIDE) && !defined({PREFIX}_COMPILATION)
#error "Only <{project}.h> can be included directly."
#endif

#include <glib.h>

G_BEGIN_DECLS

/**
 * {PREFIX}_VERSION_MAJOR:
 *
 * The major version component.
 */
#ifndef {PREFIX}_VERSION_MAJOR
#define {PREFIX}_VERSION_MAJOR (@{PREFIX}_VERSION_MAJOR@)
#endif

/**
 * {PREFIX}_VERSION_MINOR:
 *
 * The minor version component.
 */
#ifndef {PREFIX}_VERSION_MINOR
#define {PREFIX}_VERSION_MINOR (@{PREFIX}_VERSION_MINOR@)
#endif

/**
 * {PREFIX}_VERSION_MICRO:
 *
 * The micro version component.
 */
#ifndef {PREFIX}_VERSION_MICRO
#define {PREFIX}_VERSION_MICRO (@{PREFIX}_VERSION_MICRO@)
#endif

/**
 * {PREFIX}_VERSION_STRING:
 *
 * The full version string.
 */
#define {PREFIX}_VERSION_STRING "@{PREFIX}_VERSION@"

/**
 * {PREFIX}_CHECK_VERSION:
 * @major: the major version to check for
 * @minor: the minor version to check for
 * @micro: the micro version to check for
 *
 * Checks whether the library version is at least the requested version.
 *
 * Returns: %TRUE if the version is satisfied
 */
#define {PREFIX}_CHECK_VERSION(major, minor, micro) \
    (({PREFIX}_VERSION_MAJOR > (major)) || \
     ({PREFIX}_VERSION_MAJOR == (major) && {PREFIX}_VERSION_MINOR > (minor)) || \
     ({PREFIX}_VERSION_MAJOR == (major) && {PREFIX}_VERSION_MINOR == (minor) && \
      {PREFIX}_VERSION_MICRO >= (micro)))

/**
 * {prefix}_get_version:
 * @major: (out) (optional): location for major version
 * @minor: (out) (optional): location for minor version
 * @micro: (out) (optional): location for micro version
 *
 * Retrieves the runtime version of the library.
 */
void {prefix}_get_version (guint *major, guint *minor, guint *micro);

/**
 * {prefix}_get_version_string:
 *
 * Retrieves the runtime version string.
 *
 * Returns: (transfer none): the version string
 */
const gchar *{prefix}_get_version_string (void);

G_END_DECLS

#endif /* {PREFIX}_VERSION_H */
```
