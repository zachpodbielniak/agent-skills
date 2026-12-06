# Build and behavioral verification at scale

Read when planning checks for any route, especially public APIs, optional consumers, plugins, or cross-surface changes. Use [build](build/index.md) for Make recipes and [tests](tests/index.md) for complete GTest patterns.

## Make the dependency graph truthful

Keep `config.mk` for feature/dependency/flag selection, `rules.mk` for reusable compile/link/install rules, and `Makefile` for target/source orchestration. Separate release/debug output and track compiler/linker flag changes so sanitizer or feature toggles invalidate affected objects and final links. Generate and include `-MMD -MP` dependency files for library, client, tests, and examples; testing stale objects proves nothing about a header edit.

Generated headers depend on their real inputs: version template plus version configuration, schema plus generator, resource file plus resource compiler. Model these as prerequisites before parallel compilation. Keep clean separate from build execution: `make clean` followed by `make all`, never concurrent clean/build goals.

Define per-consumer source/dependency closures. A CLI target must be buildable without probing unnecessary server/GUI packages. Explicitly requested unavailable features should fail clearly; optional auto-detected features may skip only with visible diagnostics. A combined failing pkg-config query can erase all include flags, so inspect the individual missing module before adding arbitrary include paths.

Use one canonical archive for each dependency at the final link and inspect actual archive contents before assuming nested vendoring duplicates objects. Put static dependencies in resolving order; link groups address real archive cycles, not all static libraries by default. Preserve transitive system dependencies and distinguish shared `.pc` `Requires`/`Libs` from static-only requirements.

Keep scanner arguments separate from compiler flags. Supply the intended public headers/sources, namespace/prefix, library and pkg-config dependencies, and GIR search paths. The typelib compiler also needs its dependency search paths. Require warning-free scanning; coordinate sanitizer runtime settings with scanner helper execution rather than suppressing its warnings.

## Choose tests from the changed contract

| Change | Meaningful check |
|--------|------------------|
| Type/interface/boxed value | Ownership, property/signal behavior, absent vfunc, independent lifetime |
| Provider/parser | Fragmented/malformed input, canonical result, error and cancellation completion |
| CLI/TUI | Piping/exit status plus PTY interaction where changed |
| Any loop-dispatched I/O or compute | Heartbeat keeps firing while the dependency is stalled; completion on the loop thread (see [main-loop offload](main-loop-offload.md)) |
| Daemon | Heartbeat/status during slow work, teardown, private-context dispatch |
| Events/reconnect | Replay gap, duplicates, snapshot race, new stream identity |
| Web/model | Same validation across entrypoints, access checks, field metadata round-trip, conflict |
| GTK | Stale selection result, refresh coalescing, widget close during callback |
| Plugin | Build and load actual `.so`, lifecycle, dispatch reductions, missing/duplicate contract |
| Backend | Fake-contract tests plus affected real backend smoke/parity checks |
| Config/schema | Precedence, wrong kinds, failed reload, deterministic generated-output diff |
| Build | Clean build, header-triggered rebuild, selected feature/dependency closure |

New projects provide `make tests` that builds and runs the hermetic suite, or make it an alias to an execution target. Existing projects may use `tests` for compilation and `test` for execution: inspect and run the actual runner. Do not redefine existing targets without a compatibility reason. A requested plugin test must depend on the plugin build, so it cannot pass by skipping the missing `.so`.

## Isolate and bound tests

Set a private temporary root and state/cache/config/runtime/socket paths before initialization. Use temporary databases, ephemeral local ports, fixture child processes, fake adapters, and private contexts. Ensure a nonempty expected test set actually executes and record skip reasons. Normal tests must not read credentials, mutate user state, contact live services, or start real container/desktop workloads.

Use bounded deadlines and observable state predicates instead of unbounded sleeps. Exercise the failure transition itself: a source teardown test needs an armed source; cancellation needs outstanding work; a responsiveness test needs a stalled dependency and an unrelated callback that still runs. Preserve useful failure artifacts and clean only fixture-owned files on success.

Keep desktop, remote provider, real container, and deployment tests behind separate explicit targets. A skip is an untested integration, not success. Require zero compiler/scanner warnings for selected targets; fix causes without lowering warning flags. Expected runtime diagnostic tests use GTest's expected-message API only for that exact deliberate path.

## Completion evidence

Report selected targets/configurations, executed versus build-only checks, relevant skips, and missing Fedora packages. For documentation-only skill work run bundle/link checks and a realistic routing walkthrough; run representative compiled reference checks when shared C examples change. Do not claim every generated application or backend was built merely because a skill validator passed.
