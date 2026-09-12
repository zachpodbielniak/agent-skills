# State, publication, retries, and child processes

Read only when the command owns temporary files, durable output, a cache, locks, or background work. Stateless filters need none of this machinery.

## Own and publish state deliberately

Choose configurable/XDG paths with restrictive permissions where data is private. Validate empty paths, directory ownership, symlinks, and destination semantics in proportion to the operation. Create temporary names with `mktemp`; predictable `file.$$` names do not establish exclusive ownership. Never clean an entire directory merely because one cache entry failed.

Register cleanup after acquiring a resource. Keep temporary paths in a scope still alive when the EXIT trap runs; a function-local variable may already be gone under `set -u`. Preserve the original status, clean only owned artifacts, and avoid one helper overwriting another's trap. Signal handling must cause the intended termination, not return into normal processing after deleting working files. Cleanup cannot be guaranteed after SIGKILL or power loss.

Generate into a private temporary file beside the destination, check generation/validation, then rename on the same filesystem. Readers see the old or complete new file. Specify replacement/symlink and metadata semantics; atomic visibility is not crash durability. If the command streams through `tee` while generating, failed bytes may already have reached stdout even when no cache entry is published—document that distinction or buffer until success.

A cache key must include the inputs affecting output: exact argv or intentional shell source, working directory, relevant configuration/environment, and version as needed. Do not put secrets in diagnostic key material. Validate TTL units/range and clock rollback behavior. Decide concurrent-miss policy: duplicated harmless reads with atomic replacement may be acceptable; expensive/side-effectful work may need a per-key lock. `flock` locks must cover checking, producing, and publishing, and descriptors inherited by children can prolong their lifetime.

## Bounded retries

Define maximum attempts, which errors are retryable, delay/backoff limits, per-attempt timeout, and overall deadline. Return the final operation status with a useful stderr summary. Re-running a write whose response was lost may duplicate it; retry only when idempotence, deduplication, or the operation's contract makes that valid.

Download each attempt into replaceable temporary storage, validate it, then feed its consumer. Retrying a partially emitted stream into `tar`, `sh`, or another irreversible consumer produces overlapping/corrupt input. Do not copy a retry helper's incidental transport explanation as a universal networking fact; test the dependency's actual failure mode.

## Background work

Use a positive, bounded concurrency limit. Keep PIDs for children you started; collect every required result with checked `wait`, even when one fails. A loop that exits at the first failed wait can abandon the remaining jobs. Define fail-fast versus collect-all behavior and which work is cancelled.

Simple batches of N jobs are often sufficient. Use an existing GNU Parallel workflow for more scheduling features, explicitly choosing job logs and failure policy. If using `wait -n`/`-p`, verify the minimum Bash minor version; Bash 5.x is not one fixed feature set. Separate child output per job when interleaving would corrupt machine data.

On interruption, stop only owned children and reap them. Killing a shell wrapper does not necessarily kill its descendants; use a deliberately owned process group when that is the required contract, not `kill 0` against the caller's group. Avoid keeping stale PIDs after reaping.

## Example and checks

A cached report command publishes only a successful result. Fixtures prove a failed refresh preserves old data, a failed first run creates no valid entry, unrelated files survive cache clearing, and simultaneous readers never see partial content. For a batch command, run three stub children with mixed statuses and verify every launched child is accounted for before the command exits.
