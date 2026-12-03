# Opal User Service

Opal User Service provides user state, permissions, and role mapping for Opal.
It runs on Java 21 and uses the checked-in Gradle wrapper.

## Getting started

Use the [local development guide](docs/LOCAL_DEVELOPMENT.md) to start the
service with shared infrastructure, standalone Compose, or IntelliJ. The local
API defaults to port `4555`.

```bash
curl -fsS http://localhost:4555/health
```

Use the [Bruno collection](bruno/README.md) to exercise the API.

## Building and testing

| Task | Purpose |
| --- | --- |
| `./gradlew build` | Full build. See the [existing database task and exclusion](docs/TESTING.md#baseline-and-focused-commands). |
| `./gradlew test` | Unit tests. |
| `./gradlew integration` | Integration tests with Testcontainers where needed. |
| `./gradlew dbUnitTest` | Verify the [existing Draft Casefiles pgTAP suite](docs/TESTING.md#existing-pgtap-suite). |
| `./gradlew functional` | Functional checks and Serenity reporting against a running service. |
| `./gradlew smoke` | Smoke checks and Serenity reporting against a running service. |

See [Testing](docs/TESTING.md) for prerequisites, focused tasks, and reports.

## Engineering guidance

- [Agent instructions](AGENTS.md) and [repository standards](docs/REPO_GUIDELINES.md)
- [Contributing](docs/CONTRIBUTING.md) and [code review](docs/CODE_REVIEW_GUIDELINES.md)
- [OpenAPI](docs/OPENAPI_GUIDELINES.md), [database migrations](docs/DATABASE_MIGRATIONS.md),
  and [build alerts](docs/BUILD_ALERTS.md)
- Definitions of Done for [common](docs/COMMON_DEFINITION_OF_DONE.md),
  [backend](docs/BACKEND_DEFINITION_OF_DONE.md), and
  [database](docs/DATABASE_DEFINITION_OF_DONE.md) changes

## License

This project is licensed under the [MIT License](LICENSE).
