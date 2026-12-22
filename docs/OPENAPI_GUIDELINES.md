# OpenAPI Guidelines

Follow this guide when adding, moving, or renaming an Opal User Service
operation or schema.

## Source and generated artefacts

Maintain the top-level YAML files under
[`src/main/resources/openapi`](../src/main/resources/openapi/).
[`OpenApiBundler`](../src/openApi/java/uk/gov/hmcts/opal/openapi/OpenApiBundler.java)
combines them into `build/openapi-bundled.yaml`. OpenAPI Generator produces
Spring interfaces and models under `build/generated/openapi`, in
`uk.gov.hmcts.opal.generated.http.api` and `uk.gov.hmcts.opal.generated.model`.
Edit source YAML or the maintained templates under
[`openapi/templates`](../openapi/templates/) and leave generated output out
of version control.

## File ownership

| File | Purpose |
| --- | --- |
| `common.yaml` | Shared components such as `ProblemDetail` and `BusinessUnitUser`. |
| `userState.yaml` | V2 user-state operation and its payload schemas. |
| `roleMappingFileUpload.yaml` | Role-mapping CSV upload operation and its multipart request and response schemas. |

Keep operation-specific objects with their resource. Share schemas when their
meaning, constraints and lifecycle match. Use relative references between files.

```yaml
$ref: './common.yaml#/components/schemas/BusinessUnitUser'
```

The [published API](#verification) is generated from the running Spring
application. Verify whether a checked-in operation is exposed by its runtime
controller before describing it as available.

## Bundled and generated names

The bundler capitalises the first letter of the YAML filename stem and
appends the result to each component name. A name that already starts or ends
with that suffix is retained. The bundler rewrites local and relative
component references and fails on component name collisions.

| Source file | Declared name | Bundled name |
| --- | --- | --- |
| `common.yaml` | `ProblemDetail` | `ProblemDetailCommon` |
| `userState.yaml` | `UserStateResponseV2` | `UserStateResponseV2` |
| `roleMappingFileUpload.yaml` | `RoleMappingUploadResponse` | `RoleMappingUploadResponseRoleMappingFileUpload` |

Check callers and generated class names before renaming a file stem,
operation ID, or component. Check that path and method definitions have a
single owner across the source files.

## Request and response ownership

- Derive names, constraints, required fields, media types and status codes from
  the agreed contract. Verify path variables and headers against runtime
  binding, including the user-state path ID and `X-New-Login` header.
- Keep authenticated-user data, generated identifiers and other server-owned
  fields out of writable request schemas. Use `readOnly` for an isolated
  response-only property or separate schemas when the shapes differ.
- Keep downstream client and persistence models behind the service boundary.
  Use kebab-case for new API-defined HTTP headers and snake_case for new JSON
  fields, preserving existing external names and casing for compatibility.
- Trace database-backed numbers through the schema, generated model, entity
  and mapper. Verify the generated Java width for `smallint`, `integer` and
  `bigint`, using `int16`, `int32` and `int64` where appropriate.
  Preserve existing documented wire types.
- Check unauthenticated, forbidden and validation responses alongside success
  responses. For changes to Content-Digest handling, verify the configured
  request and response behaviour and any applicable headers.

## Verification

```bash
./gradlew bundleOpenApi openApiGenerate compileJava
./gradlew integration --tests '*UserPermissionsV2OpalModeIntegrationTest'
./gradlew build
```

The focused integration command is an example for V2 user state. Choose the
contract tests for the changed operation, including Legacy mode and feature
flags where applicable. Inspect the bundle for resolved references and the
generated Java signatures for the intended types. Compare the running
service's `/v3/api-docs` and Swagger UI with the actual responses. The
[publication workflow](../.github/workflows/publish-openapi.yaml) uses the
[OpenAPI publisher integration test](../src/integrationTest/java/uk/gov/hmcts/reform/opal/openapi/OpenAPIPublisherTest.java)
on pushes to `master`.
