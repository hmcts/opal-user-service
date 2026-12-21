# Agent Definition of Done – Database Supplement

Apply this supplement to Opal User Service changes that affect PostgreSQL,
Flyway, database-owned tests, or the database contract. Use the
[Common Definition of Done](COMMON_DEFINITION_OF_DONE.md) and, where the
application is also affected, the
[Backend Definition of Done](BACKEND_DEFINITION_OF_DONE.md).

## Migration and data integrity

- [ ] The version is unique across the migration tree and ordered against the
  intended branch. Previously applied migrations and checksums are preserved.
- [ ] The migration location matches the intended environments and the effective
  `FLYWAY_LOCATIONS`. Non-live fixtures and permissions stay within their
  intended role, user and business-unit scope.
- [ ] Schema, constraints, defaults, data and database object signatures match
  the application contract. Existing rows and unrelated grants are preserved.
- [ ] The migration header names the responsible human contributor and ticket,
  and carries forward verified history for replaced objects where applicable.
- [ ] Compatibility, locking, table rewrites, sequence handling, expected row
  counts and release or recovery impact have been assessed where applicable.

## Views, functions and stored procedures

- [ ] Each changed object has a defined purpose, result contract and caller.
  Parameter types and any deliberate exception behaviour match that contract.
- [ ] Transaction and validation ownership is clear. Errors preserve useful
  diagnostics and SQLSTATE without exposing personal data.
- [ ] The object and its callers have applicable verification evidence.
  Refer to [Migration headers](DATABASE_MIGRATIONS.md#migration-headers)
  for history and routine parameter documentation.

## Validation and handoff

- [ ] The applicable migration and pgTAP checks ran on a disposable database.
  The selected locations, exact commands, migration versions, assertions
  and cleanup results are recorded.
- [ ] Where relevant, an upgrade from the actual predecessor was verified
  against representative existing data and expected failure conditions.
- [ ] Application tests verify changed behaviour that crosses the database
  boundary, such as which permissions a user-state response exposes.
- [ ] The handoff records the rollout order, affected environments,
  post-migration checks, rollback or recovery approach, and scenarios that
  still need verification.

See [Database Migrations](DATABASE_MIGRATIONS.md) for implementation details
and [Testing](TESTING.md#database-migration-validation) for executable
checks and reporting.
