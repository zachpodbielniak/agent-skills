#### `{project}-{api_version}.pc.in` (library and both modes)

```
prefix=@PREFIX@
libdir=@LIBDIR@
includedir=@INCLUDEDIR@

Name: {project}-@API_VERSION@
Description: {description}
Version: @VERSION@
Requires: {deps}
Libs: -L${libdir} -l{project}-@API_VERSION@
Cflags: -I${includedir}/{project}
```
