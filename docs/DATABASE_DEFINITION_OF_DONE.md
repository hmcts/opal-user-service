# Agent Definition of Done – Database Supplement

## Applicability

Changes covered by the [adoption cutoff](../AGENTS.md#guidance-adoption-cutoff)
follow the [Common Definition of Done](COMMON_DEFINITION_OF_DONE.md). Apply
this supplement to database concerns and the
[Backend supplement](BACKEND_DEFINITION_OF_DONE.md) to affected application
concerns.

## Migration and data integrity

- [ ] Applied and base-branch migrations are preserved. New versions are
  globally unique, ordered, and selected for the intended environments.
- [ ] New SQL meets the applicable migration-header, naming, comment, and
  layout standards. The changed schema, data, and routines satisfy their
  intended contracts.
- [ ] Constraints, indexes, and locking support the expected data
  integrity and access paths. Data and permissions are scoped to the
  intended records and environments.
- [ ] Routine validation, transaction and run-status ownership, error
  behaviour, and diagnostics match the evidenced caller contract.

## Verification

- [ ] Applicable fresh database (DB-01) and predecessor upgrade (DB-03)
  checks pass and record the revisions, locations, and fixture boundaries.
- [ ] Each affected contract has applicable direct SQL evidence (DB-04)
  or a justified no-assertion decision. Expected results are independent
  of the code under test.
- [ ] Failure, re-execution, rollback, preservation, and concurrency
  cases have evidence where applicable. Required missing evidence
  identifies the gap, verification setup, and owner.
- [ ] Flyway history and relevant rerun behaviour are verified on an
  isolated target. Commands, outputs, environment, and cleanup are recorded.

## Release, documentation, and handoff

- [ ] Deployment order, compatibility, lock and data impact, and recovery
  are recorded where relevant.
- [ ] Required routine LLD drafts reflect the delivered implementation and
  have been checked against the actual routine and caller evidence.
- [ ] The handoff includes required assertions, evidence, and outstanding
  publication or human verification. Review findings affecting migration
  scope, integrity, and behaviour are resolved.

See [Database Migrations](DATABASE_MIGRATIONS.md) and
[database migration validation](TESTING.md#database-migration-validation).
