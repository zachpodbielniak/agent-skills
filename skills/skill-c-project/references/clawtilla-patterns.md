# Clawtilla as a working C reference

Inspected the sibling `clawtilla` checkout at commit `88a88fe` during this consolidation. Paths below are relative to that repository, not dependencies of this skill. Read them when Clawtilla is available and the topic applies; the reusable decisions are captured here so installed skills do not depend on a sibling checkout.

| Evidence inspected | Reusable decision |
|--------------------|-------------------|
| `README.org`, `CLAUDE.md` architecture and build sections | Put behavior in the library; daemon, CLI, GTK, web, and embedded hosts consume the same operations. |
| `config.mk` | GCC/gnu89, separate debug/release outputs, explicit transitive static dependencies, and optional GUI packages separate from headless targets. |
| `rules.mk`, `Makefile` | Real build/test targets, generated-header dependencies, and explicit GIR configuration. |
| `src/clawtilla.h`, `src/clawt-types.h` | Umbrella header and shared type declarations define the public include surface. |
| `src/agent/clawt-agent.h`, `src/agent/clawt-agent.c` | Final object, state-change signals, disconnect runtime callbacks in disposal, release remaining storage in finalization. |
| `src/computer/clawt-computer.h` | Derivable abstraction for actual interchangeable computer implementations. |
| `src/trigger/clawt-trigger-provider.h/.c` | A GInterface with documented wrappers; absent required verification methods refuse rather than report success. |
| `src/trigger/clawt-trigger-event.h/.c` | Boxed records have declared lifetime operations and annotated owned/borrowed API returns. |
| `tests/test-agent.c`, `tests/clawt-test-util.h` | Temporary state paths, fake child runtimes, meaningful lifecycle tests, and reusable cleanup. |
| `CLAUDE.md` configuration/test sections | Schema-driven config and org docs, hermetic ordinary tests, explicit integration tests. |

## Build details worth carrying forward

Clawtilla links a set of mutually dependent static archives inside `--start-group`/`--end-group`. This addresses actual cyclic archive references; do not add a group to every link command by rote. Include downstream system libraries as well. Keep optional GTK dependencies off the library/daemon link line.

The build distinguishes `tests` (compile the suite) from `test` (execute it). Verify what a target does rather than counting an exit-zero no-op as test coverage. Its test runner uses a private temporary root, checks that enough test binaries ran, and detects leaked fixture directories. Reuse those ideas where they solve a real test-isolation problem; do not hardcode Clawtilla's binary count or fixture prefix in other projects.

The GIR recipe passes scanner-specific `--pkg`, include paths, namespace/prefix, and library arguments, not the complete compiler `CFLAGS`. It uses `--warn-all --warn-error`, and separately supplies dependency GIR search paths to the scanner and typelib compiler. Sanitizer builds and scanner helper execution need coordinated runtime configuration. Read the target recipe before deciding how to validate them.

## Configuration and embedding

Clawtilla's configuration schema drives generated YAML examples/defaults and `docs/configuration-options.org`. Change its schema and regenerate those outputs together. In another project, find its source of truth rather than introducing an independent configuration table.

The daemon can share its host's main loop; core APIs therefore cannot assume a process-owned global default loop. See [async contexts](async-contexts.md). Ordinary tests avoid real model calls, networking, Podman, libvirt, or a running compositor. Bind state/workspace/socket paths to fixtures so tests do not modify a user's live environment.

## What not to copy blindly

Clawtilla currently contains `-Wno-unused-parameter` in its build flags and some source files use spaces or compact declarations. Those observations do not override the user's zero-warning-without-suppression policy or TAB/multiline style for new code. Preserve project behavior and fix warnings properly when changing code; do not copy the suppression into a new scaffold.

The fleet topology, AI runtime, workspace policies, concrete dependency list, and protocol choices are product-specific. They are examples of typed boundaries and ownership, not requirements for an unrelated C project. Existing GIO async APIs also do not need conversion merely because libdex is preferred for new futures work.
