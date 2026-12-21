# Code Review Guidelines

Review the changed behaviour in Opal User Service and the callers it affects.
Prioritise concrete correctness, security, data and deployment risks. Treat
formatting covered by automated tools as part of verification.

## Scope and severity

1. Identify the target revision and comparison base. For a branch review, use
   the merge base with the intended PR target. For a worktree review, include
   staged and unstaged changes. Record any fallback used.
2. Read the ticket or agreed scope, then inspect affected callers, tests,
   configuration, contracts and migration history.
3. Verify the relevant commands in [Testing](TESTING.md) against the reviewed
   revision. If a check is unavailable, record its prerequisites and expected
   result. Check the failed CI stage and logs when investigating a pipeline.

Use **P0** for critical risks such as widespread data loss or severe
compromise, **P1** for high-impact defects in supported behaviour, security,
migration or operation, and **P2** for reproducible defects with limited
impact. Record each finding with a file and line, the failing scenario, its
consequence and a concrete correction. List the highest-severity findings
first. Include verification results and residual risks.

## Design and implementation plans

Check that each applicable acceptance criterion has an implementation and
verification path. Where another team, repository, release or environment owns
a prerequisite, check that the plan records the owner, sequence and evidence.
See [Contributing](CONTRIBUTING.md#design-and-planning-evidence).

## Backend review checks

- Check authentication, authorisation, request binding, error responses and
  Content-Digest behaviour against the [OpenAPI guidelines](OPENAPI_GUIDELINES.md).
  For contract changes, inspect the bundled specification, generated names
  and types, and the runtime endpoint in affected modes.
- Trace changed user-state data through provisioning, role and business-unit
  membership resolution, cache refresh and synchronisation. Verify flag and
  Legacy paths where affected. Check both permitted and forbidden cases.
- Check transaction boundaries, retries, concurrency, fetch behaviour and
  data integrity. Check that downstream or persistence models stay behind
  their boundaries.
- Look for repeated mapping or validation that a maintained component already
  handles. Use real data models in tests and reserve mocks for collaborators
  where they make the behaviour easier to isolate.
- Check log content, secrets, Helm and application defaults, dependency
  changes and scoped vulnerability suppressions.

## Database review checks

- Check [migration version allocation](DATABASE_MIGRATIONS.md#naming-and-version-allocation)
  against `master`, checksum immutability, dependency order and active
  environment locations. Verify that non-live role grants reach only the
  intended users and business units.
- Verify that the
  [migration header](DATABASE_MIGRATIONS.md#required-header-fields)
  names the responsible human contributor and records the ticket and history.
- For every new or amended pgTAP suite, verify the
  [file header](TESTING.md#pgtap-file-headers) includes the filename, purpose
  and a dated change-history entry with the responsible human author and ticket.
- Check that assertions cover the actual database boundary and preservation
  of unrelated data. For role assignment, check expected grants, missing or
  extra grants, affected memberships and rollback where applicable.
- Check what the [database tests](TESTING.md#database-migration-validation)
  exercised. Look for separately recorded predecessor-upgrade evidence when
  the change depends on the pre-existing state.
- For changed views or routines, verify result shape, transaction and
  validation ownership, caller-visible errors, and SQLSTATE where applicable.
  Check migration compatibility, lock duration and the recovery plan for
  affected environments.

## Mixed application and test changes

Review test setup and assertions alongside the implementation. A pgTAP suite
can establish a role assignment in PostgreSQL. Use HTTP or service tests to
verify that the assignment is returned or enforced at the application
boundary. Check that tests restore modified fixtures and that failures would
catch the regression under review.
