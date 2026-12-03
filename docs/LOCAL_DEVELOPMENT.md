# Local development

Use Java 21, the checked-in Gradle wrapper, and Docker with Compose. User
Service listens on port `4555`. Choose shared infrastructure for the shared
PostgreSQL and Redis instances or flows involving other Opal services.

## Run with shared infrastructure

Keep the User Service and [opal-shared-infrastructure](https://github.com/hmcts/opal-shared-infrastructure)
checkouts under the same parent directory. Follow the infrastructure
repository's setup and prepare its ignored `docker-files/.env.shared`.
Use approved HMCTS registry access for private images.

From the User Service checkout, build and start the local service:

```bash
./gradlew assemble
docker compose -p opal-user-local -f docker-compose.base.yml -f docker-compose.local.yml up --build -d
```

For the published master image, use `docker-compose.master.yml` in place of
`docker-compose.local.yml` and omit `--build`. The
[base Compose file](../docker-compose.base.yml) includes the shared
infrastructure, uses `opal-db` and `redis` on the Compose network, and maps
the service port using `LOGGING_PORT`, which defaults to `4555`.

For multi-service flows, keep the participating service checkouts alongside
User Service. For example, to run local User Service with the published
Fines and Logging services, run:

```bash
docker compose -p opal-user-local \
  -f docker-compose.base.yml -f docker-compose.local.yml \
  -f ../opal-fines-service/docker-compose.base.yml -f ../opal-fines-service/docker-compose.master.yml \
  -f ../opal-logging-service/docker-compose.base.yml -f ../opal-logging-service/docker-compose.master.yml \
  up --build -d
```

Supply Legacy gateway and role-mapping storage connections when the flow
needs them. Match feature flags to the target scenario.

## Run against existing dependencies

Use `./gradlew bootRun` or run `uk.gov.hmcts.reform.opal.Application` from
IntelliJ. Start PostgreSQL and any Redis, Azurite, or Legacy dependencies the
flow exercises. For the standalone database container, start it with
`docker compose up -d opal-user-db` and set `OPAL_USER_DB_PORT=5433`.

- Set `OPAL_USER_DB_HOST`, `OPAL_USER_DB_PORT`, `OPAL_USER_DB_NAME`,
  `OPAL_USER_DB_USERNAME`, and `OPAL_USER_DB_PASSWORD` to match the database.
- Set `REDIS_CONNECTION_STRING`, `AZURE_STORAGE_CONNECTION_STRING`, and
  `OPAL_LEGACY_GATEWAY_URL` as required. Use host-reachable addresses for
  services running on the host JVM.
- Supply approved `AAD_CLIENT_ID`, `AAD_CLIENT_SECRET`, and `AAD_TENANT_ID`
  for interactive authentication. Match LaunchDarkly settings and test-account
  configuration to the flow.
- Use a local shell, private IDE configuration, or approved secret store for
  credentials. Check the application defaults and override names in
  [application.yaml](../src/main/resources/application.yaml).

## Standalone Compose

The older [standalone Compose file](../docker-compose.yml) starts the API and
PostgreSQL 17. PostgreSQL is exposed on host port `5433` and uses port `5432`
inside Compose. Its configured local credentials differ from the application's
fallback credentials. Supply matching `OPAL_USER_DB_USERNAME` and
`OPAL_USER_DB_PASSWORD` values through an untracked Compose override, for example:

```yaml
services:
  opal-user-service:
    environment:
      OPAL_USER_DB_USERNAME: ${OPAL_USER_DB_USERNAME:?Set the local database username}
      OPAL_USER_DB_PASSWORD: ${OPAL_USER_DB_PASSWORD:?Set the local database password}
```

Save the override outside the checkout, set its variables in your shell, and
use it when starting the service:

```bash
./gradlew assemble
docker compose -f docker-compose.yml -f /path/to/local-override.yml up --build -d
```

Use a reachable Redis instance when exercising Redis-backed behaviour or
checking overall health. Provide its URL in the same override. With the
older Compose CLI, see `./bin/run-in-docker.sh -h` for the legacy helper.
Use `docker compose down` with the same project and Compose files to stop
the stack while retaining volumes.

## Verify startup and exercise the API

```bash
curl -fsS http://localhost:4555/health
```

Check for `UP` and inspect dependency health for the flow. Use
[Swagger UI](http://localhost:4555/swagger-ui/index.html) or the
[Bruno collection](../bruno/README.md). Use approved test records and
confirm the target environment before state-changing requests.
[Testing](TESTING.md)
