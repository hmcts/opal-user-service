# Local development

Opal User Service uses Java 21 and the checked-in Gradle wrapper. The API
listens on port `4555` by default. Use Docker with Compose for local
dependencies.

| Startup path | Use it for |
| --- | --- |
| `./gradlew bootRun` or IntelliJ | Running and debugging the JVM application with local dependencies. |
| Shared infrastructure Compose | Running User Service with the shared PostgreSQL and Redis services and other dependencies needed by the flow. |
| Standalone Compose | Running the service in a container with its own PostgreSQL database. |

## Run the JVM application

Start a local PostgreSQL instance. The standalone Compose file can start
just the database on host port `5433`.

```bash
docker compose up -d opal-user-db
export OPAL_USER_DB_PORT=5433
export OPAL_USER_DB_USERNAME=opal-user
export OPAL_USER_DB_PASSWORD=opal-user
./gradlew bootRun
```

To debug in IntelliJ, run `uk.gov.hmcts.reform.opal.Application` with the same
environment variables. The credentials above are the disposable local values
from [docker-compose.yml](../docker-compose.yml). For an existing database,
check `OPAL_USER_DB_HOST`, `OPAL_USER_DB_PORT`, `OPAL_USER_DB_NAME`,
`OPAL_USER_DB_USERNAME`, `OPAL_USER_DB_PASSWORD` and any
`OPAL_USER_DB_OPTIONS` against the intended instance. The service migrates
its database on startup by default. See [Database Migrations](DATABASE_MIGRATIONS.md).

Use [application.yaml](../src/main/resources/application.yaml) to configure
the dependencies the flow exercises.

- For cached sessions, user state, or role mappings, run Redis and set
  `REDIS_CONNECTION_STRING` to its reachable URL. The JVM default is
  `redis://localhost:6379`.
- For Legacy user and membership lookups, set `OPAL_LEGACY_GATEWAY_URL` to the
  reachable gateway or stub. The JVM default is `http://localhost:4553/opal`.
- For role-mapping file flows, configure the Blob Storage connection with
  `AZURE_STORAGE_CONNECTION_STRING` and check `ROLE_MAPPING_STORAGE_CONTAINER_NAME`
  and `ROLE_MAPPING_FILE_NAME`. The default connection targets development storage.
- For sign-in and test-account flows, use approved `AAD_CLIENT_ID`,
  `AAD_CLIENT_SECRET`, `AAD_TENANT_ID` and `OPAL_TEST_USER_PASSWORD`
  values as applicable. Set `OPAL_TEST_USER_EMAIL` to target a different
  approved test account and `OPAL_FRONTEND_URL` for the callback host.
- For feature-controlled behaviour, check `LAUNCH_DARKLY_ENABLED`,
  `LAUNCH_DARKLY_OFFLINE_MODE` and the intended flag values. Use an approved
  `LAUNCH_DARKLY_SDK_KEY` for online evaluation.

Supply credentials through the approved secret store, terminal session, or
private IDE configuration. Keep credentials and real user data out of tracked
files and shared test evidence.

## Run with shared infrastructure

Clone `opal-shared-infrastructure` alongside this repository and prepare its
ignored `docker-files/.env.shared` file. Use approved registry access where
required. Assemble the local boot jar and start the User Service stack from
this repository.

```bash
./gradlew assemble
docker compose -p opal-user-local -f docker-compose.base.yml -f docker-compose.local.yml up --build -d
```

Use `docker-compose.master.yml` in place of `docker-compose.local.yml` to run
the published image. The [base Compose file](../docker-compose.base.yml)
includes shared infrastructure and configures Redis and the database host.
Confirm that `opal-user-db` exists in the shared PostgreSQL instance and that
the configured gateway or local stub is reachable for Legacy flows. The base
file uses `LOGGING_PORT` as its host-port override and defaults to `4555`.

To debug the JVM application, stop the User Service container, leave the
dependencies running, and configure the application with their host-accessible
addresses.

## Standalone Compose

Start the standalone database first and confirm that it accepts connections
with `pg_isready`. Supply the database service's local credentials to the
API container.

```bash
docker compose up -d opal-user-db
docker compose exec opal-user-db pg_isready -h localhost -U opal-user -d opal-user-db
```

```bash
./gradlew assemble
export OPAL_USER_DB_USERNAME=opal-user
export OPAL_USER_DB_PASSWORD=opal-user
docker compose run --build --rm --service-ports \
  -e OPAL_USER_DB_USERNAME -e OPAL_USER_DB_PASSWORD opal-user-service
```

Use the shared stack for flows requiring Redis. Use `docker compose down`
to stop the stack and retain its database volume.
Removing volumes deletes the stored data. The older launch helper documents
its options at `./bin/run-in-docker.sh -h`.

## Verify startup and exercise the API

```bash
curl -fsS http://localhost:4555/health
```

Check for `UP` and review the logs for the dependencies used in your scenario.
Use Swagger UI at `/swagger-ui/index.html` when enabled, or use the
[Bruno collection](../bruno/README.md) for health and authentication requests.
Use approved test accounts and verify the target before state-changing
requests. See [Testing](TESTING.md) for suite commands and prerequisites.
