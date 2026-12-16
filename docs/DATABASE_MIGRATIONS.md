# Database Migrations

Opal User Service owns the Flyway migration tree for `opal-user-db`. The
application configuration and Helm values define which migrations run for
each deployment. Use disposable databases for development and verification.

## Migration locations

Paths below are relative to
[`src/main/resources/db/migration`](../src/main/resources/db/migration/).

| Location | Scope |
| --- | --- |
| `ddl` | Database objects, including tables, constraints, types, views, and routines. |
| `data/allEnvs` | Reference data or configuration intended for every environment. |
| `data/nle` | Non-live data, including test-only roles and user assignments. |
| `data/dev`, `data/stg`, `data/demo`, `data/ithc`, `data/perfTest` | Environment-specific data where the relevant location is selected. |

`FLYWAY_LOCATIONS` overrides the selected locations. The
[application default](../src/main/resources/application.yaml) includes
`ddl`, `data/allEnvs`, `data/nle` and `data/dev`. The
[base Helm values](../charts/opal-user-service/values.yaml) use `ddl` and
`data/allEnvs`. Check the
[dev](../charts/opal-user-service/values.dev.template.yaml) and
[staging](../charts/opal-user-service/values.stg.template.yaml) overlays
and the effective values for the intended target. Scripts under
[`src/dbScriptUserMgt`](../src/dbScriptUserMgt/) are outside the Flyway tree.

## Naming and version allocation

Use `V1_<number>__lower_snake_case_description.sql` for new migrations.
Allocate versions across the complete tree, including environment-specific
paths. Flyway compares versions numerically, so differences in leading zeroes
alone cannot distinguish versions. Check the proposed order against
`origin/master` before finalising a pull request.

```bash
find src/main/resources/db/migration -type f -name 'V*__*.sql' -print
./bin/ci/flyway-dupe-checker.sh --mode=check-only
```

The [duplicate-check workflow](../.github/workflows/flyway-dupe-checker.yml)
fetches `master` as `origin/master`. In automatic mode it can renumber new
migrations on same-repository branches and commit and push the renames. The
`disable_migration_update` PR label selects check-only mode and is required on
fork PRs. Use the committed PR changes when checking version allocation
against the base. After a rename, check direct SQL references in pgTAP suites
and update affected test documentation or fixtures before revalidating.

## Immutability and forward fixes

Treat released or applied migrations as immutable. Correct defects with a new
forward migration and preserve historical names, versions and checksums. If a
PR-added migration has already run on a persistent target, coordinate with its
owner before allowing automated renumbering.

## Migration headers

Use a file-level header for new schema, view and data migrations. For a
routine-only migration, put one embedded header in each function or procedure
body just after its opening dollar-quote delimiter. For a mixed migration,
include both. Generated baseline migrations are exempt.

### Required header fields

Include `OPAL Program`, the file or routine name as `MODULE`, and a
`DESCRIPTION` describing the change or contract. Record the date, responsible
human author, ticket and change summary in `CHANGE HISTORY`. Confirm the
human owner for agent-assisted work if unknown. Use the filename as the
Flyway version. Embedded routine headers also document each `IN`, `OUT`
and `INOUT` parameter in signature order.

```sql
/**
 * OPAL Program
 *
 * MODULE      : <migration_filename.sql>
 *
 * DESCRIPTION : <concise purpose and scope>
 *
 * CHANGE HISTORY:
 *
 * Date        Author        Ticket        Nature of Change
 * ----------  ------------  ------------  ----------------------------------------
 * DD/MM/YYYY  <human name>  <Jira key>    <change summary>
 */
```

For a replaced view, procedure or function, carry forward trustworthy object
history from the latest authoritative definition and append the new row.
For other objects and data changes, record the current migration. Flag history
gaps without rewriting applied files.

## Safe schema changes

- Use expand, backfill and contract sequencing when the app and schema
  deploy separately. Review lock duration, table rewrites, expected
  runtime and volume before adding or validating constraints or indexes.
- Verify existing data before tightening nullability or uniqueness. Use
  named constraints and indexes aligned with nearby migrations. Document
  columns in newly created tables with `COMMENT ON COLUMN`.
- Use explicit target columns for inserts, meaningful aliases for joins and
  narrow update or delete predicates. Keep each migration focused.
- When changing a view or routine, check column order and types, signature,
  output and callers. Preserve transactional behaviour and native SQLSTATE
  where callers depend on it. Keep deliberate exceptions specific and
  suitable for logging without exposing personal data.

## Data migrations and environment scope

For grants and role changes, identify the role, permission, domain, user and
business unit, and check the corresponding memberships before writing.
Use deterministic selection and generated IDs where the data model expects
them. Verify expected row counts, unrelated grants and sequence alignment
after inserts with explicit IDs. Store test-only grants in the relevant
non-live location, and use approved synthetic data or test accounts.

## Connection configuration

Application startup uses `OPAL_USER_DB_HOST`, `OPAL_USER_DB_PORT`,
`OPAL_USER_DB_NAME`, `OPAL_USER_DB_USERNAME`, `OPAL_USER_DB_PASSWORD`,
`OPAL_USER_DB_OPTIONS` and `FLYWAY_LOCATIONS`. With
`RUN_DB_MIGRATION_ON_STARTUP=true`, startup applies migrations to the configured
target. With it disabled, the startup strategy checks the configured history
and fails if it finds a migration that has not been applied.

Direct Gradle Flyway commands use `FLYWAY_URL`, `FLYWAY_USER`,
`FLYWAY_PASSWORD` and `FLYWAY_LOCATIONS`. Set the locations explicitly for
direct tasks using `filesystem:` paths. This example selects the base Helm
migration scope.

```bash
export FLYWAY_LOCATIONS=filesystem:src/main/resources/db/migration/ddl,filesystem:src/main/resources/db/migration/data/allEnvs
```

`migratePostgresDatabase` can also take `-Pdburl` with the
`host:port/database` part of the JDBC URL. Confirm the database, credentials,
and locations before running a write task.

## Flyway commands

```bash
./gradlew flywayInfo
./gradlew flywayValidate
./gradlew flywayMigrate
./gradlew migratePostgresDatabase
```

The first two commands inspect history and validate recorded migrations.
The last two apply migrations to the configured database. Use the approved
operational procedure for administrative recovery or changes to Flyway history.

## Validation and testing

Follow [Database migration validation](TESTING.md#database-migration-validation)
for the PostgreSQL 17 and pgTAP harness. The standard task migrates an empty
database through `ddl`, `data/allEnvs` and `data/nle`, validates history and
executes database-owned assertions.

For upgrades affected by pre-existing data or deployment order, use a
separate disposable PostgreSQL target. Derive the predecessor from the
intended base revision and exact active locations, apply its migration history,
seed representative state where needed, and apply the candidate migrations
on the same target. Verify both the changed contract and preservation of
relevant existing data. Record the versions, locations, assertions, outcomes
and cleanup. Cover environment-specific locations separately when the default
harness does not select them.

Choose assertions for the actual database boundary. For a permission grant
that may mean verifying the enum, role and exact membership changes and
preservation of unrelated grants. For client-visible permission changes,
add application verification at that boundary as well.

## Release and recovery evidence

Record the target locations, deployment order, affected rows or objects,
expected locks or downtime and post-migration checks. Confirm compatibility
with current and incoming application versions. Document how to recover
database state if necessary. After a migration has applied, prefer a
forward fix or use the approved restore procedure where data loss requires it.
