# Dependencies and Fedora packages

List the actual build packages before building. This task does not require every library below. `pkg-config` module names and Fedora RPM names differ.

| Capability / pkg-config module | Fedora package |
|-------------------------------|----------------|
| Compiler, build, pkg-config frontend | `gcc`, `make`, `pkgconf-pkg-config` |
| GLib/GObject/GIO/GModule | `glib2-devel` |
| HTTP `libsoup-3.0` | `libsoup3-devel` |
| JSON `json-glib-1.0` | `json-glib-devel` |
| libdex `libdex-1` | `libdex-devel` |
| yaml-glib's libyaml dependency `yaml-0.1` | `libyaml-devel` |
| GIR scanner/compiler | `gobject-introspection-devel` |
| GTK `gtk4`, optional libadwaita | `gtk4-devel`, `libadwaita-devel` |
| Terminal UI `ncursesw`, `panelw`; optional readline | `ncurses-devel`, `readline-devel` |
| SQLite `sqlite3` | `sqlite-devel` |
| PostgreSQL `libpq` | `libpq-devel` |
| XML `libxml-2.0` | `libxml2-devel` |
| Optional Markdown rendering/mail | `cmark-devel`, `libetpan-devel` |

Read the current project dependency list and vendored `.pc` files/headers. Select only the capabilities required by each consumer; this is not a mandatory dependency set. Custom libraries may be vendored or built separately rather than available as distribution packages. Report those sources explicitly.

A missing module can make a combined `pkg-config --cflags` invocation fail and discard flags for all modules, yielding a misleading missing `glib.h` error. Diagnose the failing module before changing include paths. Ensure static consumers include required transitive archives and system libraries; `.pc` metadata appropriate for a shared library may be incomplete for a static consumer.

On Immutablue/Hyacinth Macaw, prefer incorporating packages into the image build. Do not run host `dnf`, layer packages, start an overlay, or choose a distrobox as an automatic workaround. Ask for the separately required authorization if actual host mutation is necessary. Repository dependency targets should report packages/check availability rather than silently installing them.
