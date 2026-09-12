# Configuration, generated metadata, and reload

Read when adding options, YAML loading, optional C configuration, generated defaults/docs, or module settings. Preserve an existing schema mechanism; do not introduce a competing source of truth.

## Declare once, derive consumers

For each option define canonical key/path, semantic type, default, validation bounds/choices, help, sensitivity, and reload behavior. Drive parsing/validation, embedded defaults, example configuration, reference documentation, and discovery output from that schema where the project supports generation. Commit generated artifacts only according to the project's convention and check regeneration for drift.

Properties can supply schema metadata where their semantics fit; explicit descriptors are useful for nested mappings, constraints, and field documentation. Do not maintain unrelated default constants in constructors, YAML, CLI help, and a docs table. Keep deprecated aliases at the parsing boundary and serialize canonical keys.

## Choose and document precedence

A useful new-project order is built-in defaults -> system configuration -> user/explicit file -> optional trusted C customization -> explicitly supplied CLI overrides. Existing applications may deliberately order these differently; trace current behavior before changing it. Define whether an explicit file replaces search-path discovery, how nested mappings merge, and whether arrays replace or append.

Distinguish absent values from zero/false/empty, and reject wrong node kinds rather than treating malformed input as a default. Preserve namespaced plugin configuration when its owner is responsible for interpreting it; distinguish intentional extension keys from typos in core options. Validate required module dependencies before starting services.

Resolve environment/path defaults at a defined point; tests must supply XDG/state/socket paths before GLib or the application caches them. Keep secrets out of generated examples and diagnostic dumps. A generated per-component file needs a header explaining its source of truth so users do not edit a file that reload overwrites.

## Optional C configuration

Use C customization only when executable behavior is requested or established. Prefer the existing runtime C loader/compiler; inspect its actual API. YAML remains useful for declarative settings, while C can attach callbacks or register behavior. C configuration executes with the process's authority and must be treated as trusted local code, never accepted as untrusted remote configuration.

Separate compile, symbol/ABI validation, and apply. Preserve the previous live configuration on compile/validation failure. Track resources and registered callbacks from executable configuration; logical replacement does not make static GTypes safe to unload. Read [module lifetime](modules-and-plugins.md) before implementing hot reload.

## Reload as a state transition

Parse and validate a candidate without mutating live state. Compute changes and classify options as live-update, component-restart, or process-restart. Apply only after validation; define rollback or explicit degraded state when applying an external change fails. Publish the new effective configuration only when its documented guarantees hold. Do not promise atomic rollback of irreversible external actions.

A change to enabled modules must reconcile dependency order, activation failure, hook registration, and discovery consistently. Do not delete stored module data when disabling it. The resulting effective configuration should be inspectable with secrets redacted.

## Example and verification

Add `jobs.max-concurrent` with an integer range and a default to the schema, regenerate YAML/default headers/org docs, and have both CLI help and a settings view consume that declaration. Test absent/zero/out-of-range/string inputs, each precedence layer, invalid reload preserving old state, and restart-required feedback. A deterministic regeneration test compares all tracked generated outputs, not merely successful generator exit.
