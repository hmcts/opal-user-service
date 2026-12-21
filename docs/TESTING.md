# Testing

Opal User Service has Java unit and integration tests, database-owned pgTAP
tests, and HTTP-level functional, toggle and smoke tests.

## Test levels and commands

| Level | Source | Command and prerequisites |
| --- | --- | --- |
| Unit | `src/test/java` | `./gradlew test` |
| Integration | `src/integrationTest/java` | `./gradlew integration`, for which Docker is required by the container-backed tests. |
| Database unit | `src/dbUnitTest` | `./gradlew dbUnitTest`, which requires Docker. |
| Functional, toggle and smoke | `src/functionalTest` | See [HTTP suites](#http-suites) for the commands and target setup. |

Use Java 21. Run `./gradlew build` for baseline validation. The build's
`check` task includes unit tests, integration and `dbUnitTest`. The
HTTP suites run separately. Use `./gradlew runAllStyleChecks` for all
configured Checkstyle source sets or `./gradlew jacocoTestReport` for
merged unit and integration coverage. The HTML coverage report is under
`build/jacocoHtml/`.

These commands run examples from the unit and integration suites.

```bash
./gradlew test --tests '*UserStateServiceTest'
./gradlew integration --tests '*UserPermissionsV2OpalModeIntegrationTest'
```

## Test design and evidence

Use unit tests for logic, mapping and validation with controlled dependencies.
Use integration tests for wiring, HTTP contracts, persistence, cache behaviour
and Legacy calls. Integration tests use PostgreSQL, Redis and Azurite through
[TestContainerConfig](../src/integrationTest/java/uk/gov/hmcts/reform/opal/TestContainerConfig.java)
where needed. Legacy tests use the configured stub or WireMock, depending on the
test class. Follow the nearest test's profile and fixture conventions.

Check applicable success, failure and authorisation paths. For user state and
role changes, verify the expected permission and the absence of unintended
access at the relevant business unit. Exercise the applicable flag states and
Opal or Legacy paths. Prefer real data models and synthetic, deterministic
fixtures. Restore state after tests that mutate roles, users or the database.

In review evidence, record the exact command, revision, target and result.
For a shared target, record relevant feature flags and fixture prerequisites.
List unavailable checks with their reason and expected outcome. Use ticket
tags in Cucumber scenarios where applicable and follow nearby conventions.
Keep personal data, credentials and bearer tokens out of shared output.

## HTTP suites

Start the service or select an approved target. The functional support
defaults `TEST_URL` to `http://localhost:4555`. Match the target's mode,
flags, testing-support endpoints and approved test accounts to the scenarios.
The tests can exercise state changes such as user provisioning.

| Gradle task | Scope |
| --- | --- |
| `functionalOpal` | `features/functional`, using the `@Opal` tag and excluding `@Smoke` and `@Ignore`. |
| `functionalOpalToggle` | `features/toggle`, using `@Opal` and excluding `@Ignore`. Run separately against a target with the expected flag configuration. |
| `functional` | Runs the Opal and Legacy Gradle tasks and aggregates Serenity and JUnit reports. |
| `smoke` | Runs `features/smoke` using `@Smoke` and excluding `@Ignore`, then aggregates the Serenity report. |

The `functionalLegacy` task selects `LegacyTestRunner`. The current checkout
has no such runner, so use the targeted Legacy integration tests for evidence
of Legacy behaviour.

```bash
TEST_URL=http://localhost:4555 ./gradlew functional
TEST_URL=http://localhost:4555 ./gradlew functionalOpalToggle
TEST_URL=http://localhost:4555 ./gradlew smoke
```

Aggregated HTML reports are `functional-test-report/index.html` and
`smoke-test-report/index.html`. Gradle writes JUnit results under
`build/test-results/`, including the dedicated functional toggle results at
`build/test-results/functional/opal-toggle/`. Check flags and infrastructure
before attributing a test failure to application code.

## Database migration validation

Run `./gradlew dbUnitTest` for database-owned assertions, including
permissions, role seed data and membership assignments. The
[Gradle harness](../gradle/db-unit-test.gradle) builds PostgreSQL 17 with
pgTAP, starts a disposable container and runs Flyway with the project-pinned
version. It uses `ddl`, `data/allEnvs` and `data/nle`, checks the applied
migration set, validates history and confirms that a second migrate is a no-op.

The harness rejects external database environment settings and `-Pdburl`.
It verifies that a deliberately failing framework fixture causes `pg_prove`
to fail, runs the normal `**/*_pgtap_tests.sql` suites and removes the
container. `./gradlew dbUnitTestFrameworkTest` depends on the same run.
Reports under `build/reports/dbUnitTest/` include `pg-prove.log`,
`framework-self-test.log`, `flyway.log` and `summary.txt`.

Use transaction-scoped fixtures with rollback and check explicit positive
and negative grants, unaffected memberships, and constraint or failure
behaviour as applicable. If a suite references a specific migration filename,
check it after a Flyway renumber. See the
[draft casefile role assignment tests](../src/dbUnitTest/draftCasefileRoleAssignmentTest/README.md)
for an example.

The standard harness tests the fresh migration chain. For changes requiring
predecessor-state evidence or another environment location, follow
[Database Migrations](DATABASE_MIGRATIONS.md#validation-and-testing).
Verify client-facing effects, such as membership and permission visibility
in user state, with integration or functional coverage as applicable.

## pgTAP file headers

Start each new or amended pgTAP suite with an `OPAL Program` header. Use the
SQL filename for `MODULE`, describe the behaviour covered in `DESCRIPTION`,
and record the date, confirmed human author, Jira ticket and change summary
in `CHANGE HISTORY`. For agent-assisted work, confirm the responsible
developer's name if it is unknown.

```sql
/**
 * OPAL Program
 *
 * MODULE      : <test_filename.sql>
 *
 * DESCRIPTION : <behaviour covered by this suite>
 *
 * CHANGE HISTORY:
 *
 * Date        Author        Ticket        Nature of Change
 * ----------  ------------  ------------  ----------------------------------------
 * DD/MM/YYYY  <human name>  <Jira key>    Initial pgTAP test suite.
 */
```

Use the initial entry for a new suite. For an amendment, preserve the existing
history and append an entry describing the coverage change. If an amended
suite lacks a header, use verified Git or ticket history and flag any unknown
details. Existing suites only need a header when they are next amended.

## Build and CI verification

- [GitHub CI](../.github/workflows/ci.yml) runs `./gradlew test` for pushes
  and pull requests targeting `master`.
- The [CNP pipeline](../Jenkinsfile_CNP) publishes functional and smoke
  Serenity reports for dev and staging. Look at the failed stage and target
  environment when investigating a CI result.
- The [nightly pipeline](../Jenkinsfile_nightly) sends its completed result
  separately from the regular master build. See [Build Alerts](BUILD_ALERTS.md)
  for the Teams reporting workflow and delivery checks.
- The [Flyway duplicate-check workflow](../.github/workflows/flyway-dupe-checker.yml)
  verifies migration numbering. Review any renames as described in
  [Database Migrations](DATABASE_MIGRATIONS.md#naming-and-version-allocation).
