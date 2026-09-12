# Documentation and tests are part of the repair

Read during every review. Judge whether the changed behavior is explained and exercised; the presence of a `docs/` or `tests/` directory is not coverage.

## Documentation assessment

Identify the audience and changed contract. Check help text and usage examples for CLI changes, API/ownership/error comments for library changes, configuration defaults and generated references for option changes, and architecture/operations notes for lifecycle or deployment changes. Compatibility changes may require migration/release notes under the project's conventions.

Update the existing source of truth. For schema-generated docs, change the schema/generator and regenerate; do not patch only generated output. Use org-mode for new project documentation unless the project requires a different format. Keep examples executable and aligned with actual flags, defaults, paths, error outcomes, and permissions.

Add the missing information directly when its meaning is established by implementation and intent. Do not invent an undocumented guarantee just to complete a paragraph. If observed behavior conflicts with intended behavior, fix the bug first or identify the product decision required. A one-line implementation change may need a help sentence; a protocol change may need a fuller contract.

## Test assessment

Trace the changed path into existing tests and the command that runs them. Verify assertions exercise the claimed behavior rather than simply create an object or search source text. Check that new tests/plugins/resources are registered as prerequisites and actually executed. Inspect skip conditions and fixtures before trusting a passing target.

| Change | Relevant evidence |
|--------|-------------------|
| Bug fix | Reproduce the failing trigger and assert the corrected result |
| New option/API | Valid use, invalid input, default/compatibility behavior |
| Ownership/async | Lifetime, cancellation, error completion, teardown as affected |
| Persistence/migration | Existing data, failed writes, concurrency or rollback semantics as affected |
| Wrapper/pipeline | Exact arguments, output boundaries, child failure status |
| Documentation only | Links, generation/structure, and examples where appropriate |

Add targeted tests at the existing boundary and reuse its fixtures. Keep ordinary tests hermetic; fake network/process/clock/path dependencies where supported. Do not require live credentials or mutate user state to verify a routine review repair. A real integration check belongs in the existing opt-in suite and must be reported separately if unavailable.

A test is meaningful when it distinguishes correct behavior from the identified bad behavior. For a regression, run against the original behavior in an isolated fixture when practical, or explain the failing condition the assertion detects. Avoid brittle wording assertions unless exact wording is the public contract. Do not create redundant tests for formatting-only changes.

## Routine versus substantial

Adding a case to an existing parser suite and documenting an option is routine even when the PR originally omitted both. Creating an entirely new distributed test environment or deciding a destructive migration's recovery policy may be substantial. First look for a smaller honest check or existing seam; do not declare infrastructure work necessary just because the first test approach was inconvenient.

Do the safe, clear work first. If coverage cannot establish an important contract without a decision or unavailable resource, state the specific gap and its impact on integration. Missing coverage is not waived merely because the user prefers repairs to blockers.

## Example

A PR changes retry behavior but tests only immediate success. Add a controlled failing operation, assert bounded attempts and the final status, and update the help/docs to match the retry limit. If retries could duplicate externally committed writes and the API lacks a deduplication contract, explain that unresolved semantic issue rather than blessing the change with a superficial success test.
