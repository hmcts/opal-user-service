# Repository Guidelines

These implementation guidelines apply to `opal-user-service`. Start with
[AGENTS.md](../AGENTS.md) for shared Opal skills and repository instructions.
Use checked-in build and runtime configuration to resolve command, path and
environment details.

## Project structure

| Path | Contents |
| --- | --- |
| `src/main/java` | Production code, including controllers, authentication, user and role services, repositories and configuration. |
| `src/main/resources` | Application configuration, Flyway migrations, OpenAPI sources and JSON schemas. |
| `src/openApi/java` and `openapi/templates/` | OpenAPI bundler and maintained generator templates. |
| `src/test/java` and `src/integrationTest/java` | Unit and integration tests with corresponding test resources. |
| `src/functionalTest` | Functional, feature-toggle and smoke tests, including HTTP glue and Cucumber features. |
| `src/dbUnitTest` | Database-owned SQL tests and fixtures. |
| `src/dbScriptUserMgt` | Standalone user-management SQL scripts. Flyway uses the configured migration tree instead. |
| `charts/opal-user-service/`, `config/`, `bin/` | Helm values, quality and security configuration, and development or CI helpers. |

Place changes in the existing package for the responsibility. Keep Spring
configuration under its current `config`, authentication, or feature
package. Keep Flyway startup behaviour with `config/db/migration`.

## Toolchain and formatting

Use Java 21 and the checked-in Gradle wrapper. Run `./gradlew build` for the
baseline and `./gradlew runAllStyleChecks` for the configured Checkstyle
source sets. See [Testing](TESTING.md) and [Local Development](LOCAL_DEVELOPMENT.md)
for service and Docker prerequisites.

- Follow [`.editorconfig`](../.editorconfig) and the configured Checkstyle
  rules in [build.gradle](../build.gradle). Java uses four-space indentation
  and a 120-character line limit.
- Use one top-level Java type per file, descriptive identifiers, and explicit
  types where they help explain the domain or distinguish numeric widths.
  Avoid wildcard imports. Mirror production packages in the relevant test
  source set.
- Scope any necessary suppression narrowly and document the reason. Prefer
  fixing the cause of a warning or check failure.

## Java, Spring Boot and mapping

- Keep HTTP translation in controllers, orchestration in services, and
  persistence in repositories. Prefer constructor injection for required
  collaborators and method-parameter injection in configuration.
- Reuse nearby validators, mappers, exception handlers and services when
  their behaviour matches. Keep legacy gateway, repository and other
  downstream models out of public HTTP contracts.
- Follow nearby MapStruct conventions. Check whether standard mapping can
  express a field before adding a custom converter. For role flags, domain
  codes and user status values, preserve the agreed wire and database
  representations, including unknown or unavailable values.
- Use the narrowest appropriate transaction boundary. Keep related writes
  atomic and verify read-only operations, query counts, fetch behaviour and
  locking where relevant. Use typed repositories, specifications and
  projections where they express the query. Keep necessary database-specific
  SQL with the persistence boundary.

## HTTP, permissions and caching

- Follow [OpenAPI Guidelines](OPENAPI_GUIDELINES.md) for operation ownership,
  generated interfaces, media types and compatibility.
- Use the authenticated identity when resolving current-user state. Review
  role and permission changes at the user, domain and business-unit boundaries.
  Verify allowed access and the corresponding denied case.
- Verify the Opal and Legacy paths that a change affects, including fallback
  and synchronisation behaviour. Trace cache keys, refresh and invalidation
  where a change can affect the permissions a client sees.
- Treat Content-Digest and authentication or authorisation changes as
  contract changes. Verify configured request and response behaviour through
  the application entry point.

## Persistence and Flyway

Follow [Database Migrations](DATABASE_MIGRATIONS.md) for append-only changes
and validation. Keep test-only role grants in the appropriate non-live
location and check the selected locations in the User Service Helm values.
Any change to permission seed data should prove its scope and preserve
unrelated memberships and role assignments.

## Configuration and security

- Align application defaults, environment variables, Helm values and
  deployment-secret names for the environments affected by a change.
- Verify startup, health or application mode where affected, including
  automated role-mapping refresh and the normal HTTP service mode.
- Use approved secret handling and synthetic test records. Avoid logging
  tokens, user identifiers where sensitive, real role-mapping CSV contents,
  or full payloads. Preserve intentional audit behaviour.
- For a shared library or framework update, check generated interfaces,
  startup, security filters, serialisation and affected runtime callers.
  Document any vulnerability suppression with its rationale, scope and expiry.

## Testing and delivery

Add tests at the level that owns the behaviour. Cover requested changes and
regressions, and keep fixture setup deterministic. Use
[Testing](TESTING.md) to select suites and record evidence. See
[Contributing](CONTRIBUTING.md) for the pull request and
[Code Review Guidelines](CODE_REVIEW_GUIDELINES.md) for review.
