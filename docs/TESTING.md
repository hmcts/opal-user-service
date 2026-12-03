# Testing

## Test levels

| Level | Location | What it proves |
| --- | --- | --- |
| Unit | `src/test/java` | Focused logic, mapping, validation, or error paths. |
| Integration | `src/integrationTest/java` | Spring web slices, HTTP contracts, persistence, or dependencies. |
| Database SQL | Disposable PostgreSQL | Database-owned schema, data, and behaviour through direct SQL checks. |
| Functional and smoke | `src/functionalTest` | HTTP behaviour against a running service using Cucumber and Serenity. |

## Baseline and focused commands

```bash
./gradlew test --tests '<fully.qualified.UnitTest>'
./gradlew integration --tests '<fully.qualified.IntegrationTest>'
./gradlew checkstyleMain
```

`build` and `jacocoTestReport` invoke the
[existing pgTAP suite](#existing-pgtap-suite) through `check`. To run the
build or coverage report without that task, use `./gradlew build -x dbUnitTest` or
`./gradlew jacocoTestReport -x dbUnitTest` and record the exclusion.
[Gradle build](../build.gradle)

Docker is required for container-backed integration tests and `dbUnitTest`. Use
`./gradlew runAllStyleChecks` for all configured Java source sets. JaCoCo
combines unit and integration results and writes HTML to `build/jacocoHtml/`.

## Test design

### Choosing test coverage

Find the tests for the affected behaviour and inspect their assertions.
Reuse coverage that already proves the required outcome. Update the existing
test when its expected behaviour changes, preserving its other assertions
where they still apply.

- Add a focused case for a distinct outcome or uncovered regression. Reuse
  existing test classes and fixtures where they fit. If only the input
  varies, consider adding a row to an existing parameterised test. Keep tests
  independent and failures easy to diagnose.
- Use the narrowest test level that proves the behaviour. Use unit tests for
  isolated logic, validation, mapping, security decisions, and error handling.
  Use integration or functional tests for outcomes that depend on boundaries
  such as transactions, Spring wiring, or multi-service flows.
- Add coverage alongside a broader test only when it provides distinct
  evidence. When replacing broader coverage, preserve the relevant outcomes
  and boundary checks. Tests that exercise frameworks, libraries, or generated
  code should verify the service behaviour or configuration that uses them.
- Keep unit tests independent of Docker, external services, real sleeps,
  and wall-clock polling. Reuse existing Spring contexts and fixtures. For
  a new Spring context, container, or substantial wait, explain what it
  proves and why a lighter setup is insufficient in the PR draft.
  [Integration tests](#integration-tests)

### Assertions and fixtures

- Assert observable results, including applicable success, empty, invalid,
  failure, and authorisation paths. Use real value objects and reserve mocks
  for collaborators and external boundaries.
- For state-changing HTTP scenarios, verify the response and the resulting
  state when persistence is part of the contract.
- Use isolated, deterministic fixtures in database-backed tests. For
  functional and smoke tests, create and clean up test data through supported
  interfaces. Verify the target before writing to a running service.
- Cover Opal and Legacy paths where both are affected. Use only supplied Jira
  keys in test metadata. Keep test-account configuration and sensitive data
  out of tracked test files and shared evidence.

## Integration tests

Reuse the existing Spring context and profile for the behaviour. Use
`@WebMvcTest` for focused HTTP handling and the existing full-context bases
for persistence and service wiring. The shared
[`TestContainerConfig`](../src/integrationTest/java/uk/gov/hmcts/reform/opal/TestContainerConfig.java)
provides PostgreSQL 17, Redis, and Azurite.

Legacy integration tests can use WireMock or the configured Legacy stub.
The [Legacy stub config](../src/integrationTest/java/uk/gov/hmcts/reform/opal/LegacyStubContainerConfig.java)
defaults to a private registry image, with `OPAL_LEGACY_STUB_IMAGE` available
for an approved override. Check whether the selected tests need the stub or
registry access. The standard integration task writes Gradle test reports
under `build/reports/tests/integration/` and `build/test-results/integration/`.

## Database migration validation

Use plain SQL and the project's pinned Flyway version against disposable
PostgreSQL. Point Flyway and the SQL client at the same verification database.
Use the applicable migration locations and representative synthetic fixtures.
[Flyway connection and commands](DATABASE_MIGRATIONS.md#connection-configuration)

- For DB-01, apply the selected migration chain to an empty database.
  Verify the applied history, validate, and confirm a second migrate is a
  no-op where applicable.
- For DB-03, apply the actual predecessor revision and representative
  fixtures to an isolated database. Apply the candidate to the same database,
  verify the changed and preserved behaviour, validate, and check the rerun.
- For DB-04, run repeatable direct SQL assertions for the changed contract.
  Use independent expected values and ensure a mismatch fails the check. For
  example, a plain SQL script can raise an exception on mismatch and run with
  `psql -X -v ON_ERROR_STOP=1 -f assertions.sql` against the configured
  disposable target.
  [DB-04 boundary contract](DATABASE_MIGRATIONS.md#db-04-migration-specific-boundary-contract)
- For required concurrency checks, use independent database sessions and
  bounded coordination. Identify each scenario that remains unverified and
  the setup or tooling needed to verify it.

Record the revisions, locations, fixtures, commands, expected and actual
results, and cleanup. Justify inapplicable paths and no-assertion decisions.

## Existing pgTAP suite

The checked-in suite tests Draft Casefiles creator and checker role
assignments. Run it to verify or maintain those tests. pgTAP remains
unapproved as a general testing standard. Use the
[direct PostgreSQL workflow](#database-migration-validation) as the
default for new migration evidence.

```bash
./gradlew dbUnitTest
```

Run from the repository root with Docker running and external database
settings unset. The runner rejects external database settings and provisions
its own disposable PostgreSQL 17 container. It applies `ddl`,
`data/allEnvs`, and `data/nle` using the pinned Flyway version, verifies the
applied migrations, validates the history, and checks that a second migrate
is a no-op. It verifies that `pg_prove` rejects the deliberate failure
fixture, then runs the suites. This covers a fresh database in those
locations. Use separate checks for a predecessor upgrade or other locations.

The runner discovers `*_pgtap_tests.sql` recursively under `src/dbUnitTest`.
When maintaining the existing suites, keep fixtures self-contained and
transactional, use independently derived expected results, and retain
`ON_ERROR_STOP`, TAP output, and the final rollback. Describe which migration
or controlled fixture each assertion proves. Keep the pgTAP extension and
test helpers in the disposable test database.

Check `build/reports/dbUnitTest/summary.txt` for the result and cleanup.
Use `flyway.log`, `pg-prove.log`, and `framework-self-test.log` to diagnose
migration, assertion, and framework failures respectively.
[Runner](../gradle/db-unit-test.gradle) ·
[Draft Casefiles suite](../src/dbUnitTest/draftCasefileRoleAssignmentTest/README.md)

## Functional test tasks

Functional and smoke tasks target `http://localhost:4555` by default. Set
`TEST_URL` to select an approved environment with appropriate test users,
data, and feature flags.

| Task | Runner or output |
| --- | --- |
| `functionalOpal` | Opal scenarios in `features/functional`. XML in `build/test-results/functional/opal/`. |
| `functionalOpalToggle` | Toggle scenarios in `features/toggle`. XML in `build/test-results/functional/opal-toggle/`. Run against the expected flag configuration. |
| `functionalLegacy` | Registered to select `LegacyTestRunner`. The checkout has no matching runner. |
| `functional` | Runs the Opal and Legacy tasks and aggregates their results. Serenity HTML is copied to `functional-test-report/index.html`. |
| `smokeOpal` | Smoke scenarios in `features/smoke`. XML in `build/test-results/smoke/`. |
| `smoke` | Runs `smokeOpal` and copies Serenity HTML to `smoke-test-report/index.html`. |

```bash
TEST_URL=http://localhost:4555 ./gradlew functionalOpal
TEST_URL=https://your-approved-target.example ./gradlew functionalOpalToggle
```

Replace the placeholder host before running the second command. Use
`functionalOpalToggle` explicitly for toggle coverage. The `functional`
aggregate excludes that task.

## Build and CI verification

- The [GitHub CI workflow](../.github/workflows/ci.yml) runs `./gradlew test`
  for master pushes and PRs targeting master. The
  [Flyway workflow](../.github/workflows/flyway-dupe-checker.yml) checks
  versioning separately.
- [Jenkins CNP](../Jenkinsfile_CNP) uses the shared Infrastructure pipeline.
  Its local hooks archive Serenity functional and smoke reports from the
  dev and staging test stages.
- [Nightly Jenkins](../Jenkinsfile_nightly) uses the shared nightly pipeline
  and schedules a weekday run during the Jenkins 07:00 hour. Its result
  dispatch is independent of regular master status.
  [Build alerts](BUILD_ALERTS.md)
- For shared-library upgrades, trace affected clients, configuration, and
  generated contracts. Verify the affected usages and downstream
  compatibility with the pinned dependency version.

Record the exact command, revision, target environment, and result for each
relevant check. For skipped checks, record the reason, required setup, and
expected result. Use the failing CI stage, logs, and reports when diagnosing
CI results.
