#### `docs/building.org`

Write org-mode documentation with the standard project document headers. List the real Fedora build packages and explain any vendored dependencies. Document the implemented targets and options, distinguishing test compilation from execution.

```org
* Build and test

#+begin_src bash
make print-deps
make
make DEBUG=1
make tests
make test
#+end_src

* Build options

Document DEBUG, ASAN, UBSAN, GIR, PREFIX, and optional features only when supported by the generated Makefiles.
```

Document missing-dependency handling as package reporting and the authorized image-build workflow. Do not instruct agents to run a host package installer. Update this document whenever target behavior changes.
