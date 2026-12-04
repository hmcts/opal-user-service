# Repository Guidelines

Use this guide for implementation standards in `opal-user-service`.
The checked-in build, application configuration, and deployment definitions
establish the executable baseline. Correct discrepancies in affected guidance.

## Project structure and toolchain

- Use Java 21 and the checked-in Gradle wrapper. See
  [build.gradle](../build.gradle) for configured versions, source sets,
  generation, verification, and packaging tasks.
- Put production Java in `src/main/java` and runtime resources in
  `src/main/resources`. Follow nearby packages for controllers, services,
  persistence, authentication, and role mapping.
- Use `src/test`, `src/integrationTest`, and `src/functionalTest` for
  the applicable application test level.
  [Testing](TESTING.md)
- Keep Flyway migrations under `src/main/resources/db/migration`, Helm
  configuration under `charts/opal-user-service`, and supporting scripts
  under `bin`.

## Formatting and naming

- Follow [.editorconfig](../.editorconfig), the maintained IDE settings,
  and configured Checkstyle checks. Use four-space Java indentation,
  the configured 120-character line limit, and explicit imports.
- Use descriptive UpperCamelCase type names and lowerCamelCase method,
  field, and variable names. Keep test package placement and names aligned
  with nearby tests.
- Keep suppressions narrow. Record the reason and supporting evidence.

## Java and Spring Boot

- Use constructor injection for required collaborators. Keep configuration
  explicit and narrowly scoped and preserve conditional behaviour and
  environment overrides.
- Let controllers handle HTTP translation, services own orchestration and
  transaction boundaries, and repositories own persistence. Place new code
  with the feature that owns it.
- Keep HTTP, persistence, and Legacy models separate. Map at the relevant
  boundary and reuse existing mappers. Use explicit domain conversions for
  coded permissions, defaults, and legacy compatibility.
- Prefer explicit types and immutable inputs where practical. Preserve useful
  failure context and expected HTTP or startup behaviour when translating
  errors. Avoid hidden network calls and shared mutable state.

## HTTP and OpenAPI

- Preserve authentication and authorisation boundaries and validate inputs
  at the HTTP boundary. Check endpoint access against
  [SecurityConfig](../src/main/java/uk/gov/hmcts/reform/opal/authentication/config/SecurityConfig.java).
- Use accurate status codes and response types. Keep persistence entities
  internal and verify any changed request, response, or error contract.
- Keep source contracts, generated boundaries, and `springdoc.packagesToScan`
  aligned with the owning routes. Follow [OpenAPI Guidelines](OPENAPI_GUIDELINES.md).

## Persistence and migrations

- Use the configured datasource and transaction manager. Scope transactions
  to the complete service operation. Use read-only transactions where appropriate.
- Preserve PostgreSQL numeric widths and nullability through entities, DTOs,
  and contracts. Fetch the required graph deliberately and check query volume
  and locking where they can affect behaviour.
- Keep applied and base-branch migrations immutable. Assess data scope,
  deployment order, lock duration, recovery, and compatibility. Follow the
  [migration guide](DATABASE_MIGRATIONS.md) for version allocation, headers,
  and required PostgreSQL evidence.

## Configuration, operations, and security

- Keep local defaults, environment overrides, mounted secrets, and Helm values
  aligned. Document changes to defaults, credentials required at runtime, and
  rollout implications. Verify affected management endpoints such as
  `/health` and `/prometheus`.
- Use structured logging with useful diagnostic context. Keep secrets,
  credentials, tokens, personal data, production records, and full sensitive
  payloads out of logs, fixtures, code, and review evidence.
- Validate untrusted inputs and parameterise SQL. Preserve security controls
  around authentication, authorisation, transport, dependencies, and platform
  configuration within the agreed scope.
- Keep dependency changes scoped to the work. For a CVE suppression,
  record its identifier, rationale, scope, expiry, and mitigating controls.
  [Suppression configuration](../config/owasp/suppressions.xml)

## Testing and delivery

- Check current coverage first and test observable effects and failure
  boundaries at the narrowest suitable level.
  [Choosing test coverage](TESTING.md#choosing-test-coverage)
- Use the existing container fixtures for integration tests and
  [DB-04 evidence](DATABASE_MIGRATIONS.md#db-04-migration-specific-boundary-contract)
  for changed database behaviour.
- Update relevant docs and report the checks run, their results, and the
  setup and expected result for any outstanding verification.
  [Contributing](CONTRIBUTING.md)
