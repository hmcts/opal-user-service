# Code Review Guidelines

Review the changed code, documentation, and affected behaviour. Report
concrete correctness, security, data, operational, and delivery defects
introduced or worsened by the change.

## Severity

| Severity | Impact |
| --- | --- |
| P0 critical | Widespread or irreversible harm, sensitive-data exposure, or critical compromise. |
| P1 high | Material breakage of supported behaviour, data integrity, security, migration safety, or deployment. |
| P2 medium | Reproducible material defect with limited impact. |

Keep style preferences and optional improvements advisory. Routine formatting
and existing issues outside the change only warrant findings when the change
introduces or worsens a concrete defect.

## Resolve the review scope

1. Establish the repository, inspected revision, and comparison base.
   Review staged, unstaged, and relevant new files for a worktree review.
   Use the first parent for a commit review and the intended merge base
   for a branch review.
2. Inspect affected callers, tests, configuration, deployment, migrations,
   and API contracts. Preserve unrelated work and state any fallback used
   to establish the scope.
3. Use applicable checks in [Testing](TESTING.md). Report exact results
   and the setup and expected result for required checks that could not run.

## Design and implementation-plan review

Map the agreed outcomes or Acceptance Criteria to the inspected baseline,
proposed changes, verification, and handoff. Check applicable Definitions of
Done and the available verification mechanisms. Confirm required enabling
work has defined ownership, delivery order, and acceptance checks. Report a
missing mandatory completion route as a delivery finding when the plan
claims to cover the complete delivery.
[Design and planning evidence](CONTRIBUTING.md#design-and-planning-evidence)

## Backend review checks

- Verify request and response contracts, validation, error mapping,
  authentication, and authorisation across affected Opal and Legacy
  behaviour. Check bundled names and generated types for API changes.
  [OpenAPI Guidelines](OPENAPI_GUIDELINES.md)
- Check transaction boundaries, locking, fetch behaviour, query count,
  data integrity, and sensitive logging.
- Check compatibility of configuration, environment and Helm overrides,
  surfaced diagnostics, management endpoints, and dependency suppressions.
- Look for coverage of changed success, failure, and regression paths.
  Check that functional and smoke writes use supported interfaces.
  [Test design](TESTING.md#test-design)

## Test coverage review

- Check what each new test proves and whether an existing case or cheaper
  test level could prove it. If a focused test replaces broader coverage,
  confirm it preserves the relevant outcomes and boundary checks.
- Check the reason for a new Spring context, container, or substantial wait.
  [Choosing test coverage](TESTING.md#choosing-test-coverage)

## Database review checks

- Check Flyway ordering, environment scope, immutable history, safe rollout,
  and headers, including attribution to the responsible human.
  [Database Migrations](DATABASE_MIGRATIONS.md)
- Verify exact affected objects and rows, preserved data and permissions,
  and applicable DB-04 evidence for fresh and predecessor states. Check that
  repeatable SQL assertions prove the changed contract. Confirm each
  justified no-assertion decision.
- For changes to the existing pgTAP suite, check that fixtures roll back,
  assertions prove the intended outcomes, and the runner reports success
  and cleanup. [Existing pgTAP suite](TESTING.md#existing-pgtap-suite)
- Check routine inputs and outputs, transaction and run-status ownership,
  locks, retries, SQLSTATE, caller-visible messages, and diagnostics.
  Verify changes to error exposure through affected response or log
  boundaries. [Exception messages and defaults](DATABASE_MIGRATIONS.md#exception-messages-and-defaults)
- Confirm required fixtures, environments, and concurrency scenarios are
  reproducible. Review LLD drafts against implementation and record external
  publication status from requester-supplied evidence.
  [Database migration validation](TESTING.md#database-migration-validation)

## Mixed application and test changes

Record a manual check that QA contributions are limited to tests and test
support, and that developers own application changes, including
agent-assisted changes. Use available evidence and leave contributor roles
unconfirmed when evidence is missing.

## Review output

Order findings by severity. Include the smallest useful line range, triggering
scenario, impact, and practical correction. State when there are no
qualifying findings. Report unverified assumptions and pending checks.
