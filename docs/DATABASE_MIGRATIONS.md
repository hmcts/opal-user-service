# Database Migrations

User Service owns the Flyway migrations for its PostgreSQL database.
The checked-in migration tree, application configuration, and Helm values
define the effective locations. See the
[adoption cutoff](../AGENTS.md#guidance-adoption-cutoff) for open PRs.

## Migration locations

All locations are under [src/main/resources/db/migration](../src/main/resources/db/migration/).

| Location | Scope |
| --- | --- |
| `ddl` | Tables, views, types, constraints, indexes, and routines. |
| `data/allEnvs` | Reference and configuration data shared across environments. |
| `data/{demo,dev,ithc,nle,perfTest,stg}` | Data confined to the selected environment scope. |

`FLYWAY_LOCATIONS` selects the active locations. The application defaults
include `ddl`, `data/allEnvs`, `data/nle`, and `data/dev`. Check the
intended target and its overrides.
[Application configuration](../src/main/resources/application.yaml) ·
[Helm chart](../charts/opal-user-service/)

## Naming and version allocation

Use `V1_<number>__lower_snake_case_description.sql`. Allocate a unique
numeric version across the entire tree, including environment data. Leading
zeroes do not distinguish versions. Review the intended PR base before
finalising the version and check local filenames with:

```bash
bash bin/ci/flyway-dupe-checker.sh --mode=check-only
```

The [Flyway PR workflow](../.github/workflows/flyway-dupe-checker.yml)
fetches the base repository's `master` into `origin/master`. In auto-update
mode the checker compares against that ref and can renumber PR-added
migrations on same-repository branches. The `disable_migration_update`
label selects check-only mode and is required for fork PRs. After a rename,
review affected SQL ordering, update references in tests and docs, and
repeat applicable verification.

## Immutability and forward fixes

Preserve applied and base-branch migration filenames, checksums, and
historical gaps. Correct an applied change with a later forward migration.
If a PR-added migration ran in a persistent environment, coordinate with its
owner and select check-only mode while resolving the deployment history.

## Migration headers

Use a file-level header for new schema, view, and data migrations. For a
routine-only migration, place an embedded header immediately after the
opening dollar quote of each function or procedure body. For a mixed
migration, use both. Generated baselines are exempt.

### Required header fields

Include `OPAL Program`, `MODULE`, `DESCRIPTION`, and a `CHANGE HISTORY` with
`Date`, `Author`, `Ticket`, and `Nature of Change`. Use the filename for a
file-level module and the routine name for an embedded module. Use the
confirmed responsible human author and the requester-supplied ticket key.
Record unticketed context in the handoff. Derive the version from the
filename. Embedded headers also describe every `IN`, `OUT`, and `INOUT`
parameter in signature order.

Record the current change for tables, columns, types, indexes, constraints,
sequences, and data. For a replaced view or routine, carry forward trusted
object history from the latest authoritative migration or baseline and append
the new change. Raise discrepancies and preserve historical attribution.

### Standard migration and view template

```sql
/**
 * OPAL Program
 *
 * MODULE      : <migration_filename.sql>
 *
 * DESCRIPTION : <purpose and scope>
 *
 * CHANGE HISTORY:
 *
 * Date        Author        Ticket        Nature of Change
 * ----------  ------------  ------------  ----------------------------------------
 * DD/MM/YYYY  <author>      <ticket>      <change summary>
 */
```

### Stored procedure and function template

```sql
AS $$
/**
 * OPAL Program
 *
 * MODULE      : <routine_name>
 *
 * DESCRIPTION : <purpose and behaviour>
 *
 * PARAMETERS  : IN    <parameter>  - <meaning>
 *             : OUT   <parameter>  - <meaning>
 *             : INOUT <parameter>  - <meaning>
 *
 * CHANGE HISTORY:
 *
 * Date        Author        Ticket        Nature of Change
 * ----------  ------------  ------------  ----------------------------------------
 * DD/MM/YYYY  <author>      <ticket>      <change summary>
 */
```

## Safe schema changes and SQL readability

- Assess locks, table rewrites, index creation, constraint validation,
  data volume, and rollout compatibility. Use expand, backfill, and contract
  sequencing when the application and schema deploy separately.
- Verify existing data before adding restrictive constraints. Name
  constraints and indexes explicitly and keep each migration focused.
- Include a descriptive `COMMENT ON COLUMN` for every column when creating
  a persistent table. Align new column declarations and keep each
  `COMMENT ON COLUMN` statement on one line.
- Place each `INSERT` column and its corresponding value on its own line
  in matching order. Preserve defaults, casts, column order, and
  `RETURNING` behaviour where applicable.
- Use established SQL names and descriptive routine variables. Use named
  constants for fixed bounds, short comments for non-obvious work, and
  whitespace that separates major blocks. Preserve quoted identifiers and
  the spelling of application-defined routines.

## Data migrations and environment scope

Select the narrowest directory that matches the deployment scope. Check role
and business-unit assignments for exact intended grants, preservation of
unrelated rows, and repeat or failure behaviour where relevant. Use approved
synthetic or seeded records for verification and protect sensitive data in
evidence.

## Connection configuration

The application uses the configured `OPAL_USER_DB_*` datasource settings
for Flyway and defaults to running migrations at startup. When
`RUN_DB_MIGRATION_ON_STARTUP=false`, startup checks the selected history
and fails on pending migrations.

Gradle Flyway tasks read `FLYWAY_URL`, `FLYWAY_USER`, `FLYWAY_PASSWORD`,
and `FLYWAY_LOCATIONS`. The custom `migratePostgresDatabase` task also
accepts `-Pdburl` for a target without the `jdbc:postgresql://` prefix.
Use approved secret handling and verify the effective target, locations,
and authority before execution.
[Gradle configuration](../build.gradle)

## Flyway commands

```bash
./gradlew flywayInfo
./gradlew flywayValidate
./gradlew flywayMigrate
./gradlew migratePostgresDatabase
```

The first two inspect state and validate history. The migration commands
write to the configured database. Use disposable targets for development
verification. Flyway clean, repair, baseline, or direct history changes
require explicit authority and an agreed recovery procedure.

## Validation and testing

Use the [database migration validation workflow](TESTING.md#database-migration-validation)
for repeatable SQL checks against disposable PostgreSQL. Record PostgreSQL
and Flyway versions, selected locations, revisions, exact assertions, results,
and cleanup. Explain each inapplicable or unverified path.

### DB-01 fresh-database contract

Apply the selected migration chain to empty, disposable PostgreSQL.
Verify the applied set, Flyway validation, and a no-op rerun where
applicable. Run direct assertions for the affected objects and data.

### DB-03 upgrade-path validation

Use the actual predecessor revision and active Flyway locations for each
applicable environment. Verify append-only history, apply the predecessor
and representative pre-existing data to disposable PostgreSQL, and apply
the candidate migrations to that same database. Check affected behaviour,
preservation of existing state, migration history, validation, and the
rerun. Record the predecessor and candidate revisions and fixture boundaries.

### DB-04 migration-specific boundary contract

Declare the changed database contract and the direct PostgreSQL assertions
that prove it. Select the applicable boundaries, such as types, defaults,
nullability, keys, constraints, views, column comments, privileges, routine
outcomes, or affected rows. Use independent expected values.

- Reuse repeatable plain SQL checks that prove the changed contract. Add
  or update focused SQL assertions for uncovered outcomes. For a small
  migration, a focused direct check on a disposable target can provide
  sufficient evidence.
- Record the exact SQL or command, target configuration, expected result,
  and actual result. Use an assertion or exit status that exposes mismatches.
- Identify which assertions cover DB-01, DB-03, or both. Record why a path
  is inapplicable. If no direct assertion is needed, record and justify
  `No migration-specific boundary assertions required`.

Keep the declaration with the SQL checks or in the local verification evidence.
When an [existing pgTAP assertion](TESTING.md#existing-pgtap-suite) is relevant,
record the exact outcome and migration path it covers. Use separate evidence
for applicable upgrade paths and locations outside the runner.
Use application integration tests for the separate caller contract.

## Functions and stored procedures

Document the routine's inputs, outputs, affected rows, side effects, error
contracts, transaction boundaries, locking, and retry behaviour. For
backend-owned routines, the service owns transactions and run-status
updates. Preserve documented database-owned orchestration during scoped
forward changes. An ownership change requires an agreed boundary and tests
for affected transaction outcomes and persisted status.

Keep validation at its evidenced owner. Preserve integrity rules that
constraints cannot express and justify explicit checks that duplicate a
constraint. Justify locks against the actual transaction lifetime and
concurrent operations. Verify routine outcomes in direct SQL, including
applicable failure, transaction, and concurrency scenarios.

### Exception messages and defaults

Use native PostgreSQL failures where they satisfy the contract. Use a bare
`RAISE` in an exception handler when the original error should propagate.
For deliberate exceptions or translations, record the extra semantic
protection or caller requirement and verify SQLSTATE, tested messages, and
applicable diagnostics. Preserve established caller behaviour and verify
response and log handling when error exposure changes.

## Routine LLD documentation

When the supplied ticket requires an LLD, prepare a local draft from the
delivered code and evidence. Link the supplied ticket and design references.
State the routine purpose, verified callers, and database dependencies.
Document effective signatures, parameter modes, defaults, output shape,
row effects, workflow, failure handling, and performance considerations.
Identify transaction, validation, and run-status owners and distinguish
measured results from code-based expectations.

Use a diagram when branches, loops, or orchestration need it. Verify the
render at its intended size and compare its decisions, calls, outcomes, and
error paths with the implementation. Keep the source with the local draft.
Publication and published readback follow the manual handoff policy.
[Agent execution](../AGENTS.md#agent-execution)

## Release and recovery evidence

Record affected targets, locations, deployment order, compatibility,
expected row count, locking, duration, and post-migration checks. Plan
application rollback and database recovery separately. For applied
migrations, use a forward fix or an approved recovery procedure suited to
the data impact.
