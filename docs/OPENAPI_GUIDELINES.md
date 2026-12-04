# OpenAPI Guidelines

## Source and generated artefacts

Edit the [source YAML](../src/main/resources/openapi/) for the generated API
contracts. The [OpenApiBundler](../src/openApi/java/uk/gov/hmcts/opal/openapi/OpenApiBundler.java)
combines the files into `build/openapi-bundled.yaml`. OpenAPI Generator uses
the maintained [templates](../openapi/templates/) and writes Spring interfaces
and models under `build/generated/openapi/`. Keep generated artefacts out of
version control.

## File ownership and component names

| Source | Ownership |
| --- | --- |
| [common.yaml](../src/main/resources/openapi/common.yaml) | Shared components including `ETag`, `ProblemDetail`, and `BusinessUnitUser`. |
| [userState.yaml](../src/main/resources/openapi/userState.yaml) | `GET /v2/users/{id}/state` and its resource-owned response schemas. |
| [roleMappingFileUpload.yaml](../src/main/resources/openapi/roleMappingFileUpload.yaml) | `POST /users/role-mapping/upload` and its multipart request and response schemas. |

Keep schemas with the resource that owns them. Share a component when its
meaning, required fields, and lifecycle match across uses. Use relative
references such as `./common.yaml#/components/schemas/ProblemDetail`.

The bundler appends the capitalised file stem to component names unless the
name already starts or ends with that stem. It rewrites local and relative
component references. For example, `ProblemDetail` becomes
`ProblemDetailCommon` and `UserStateResponseV2` retains its declared name.
Check downstream usages before changing a file stem, component name, operation
ID, or generator rule.

## Request and response contracts

- Preserve existing wire names, numeric widths, HTTP status and header
  semantics, and requiredness. Use separate request and response models
  when their fields or validation rules differ.
- Keep server-owned identifiers, timestamps, and authenticated-user data
  out of request bodies unless the operation explicitly accepts them.
  A response schema generates a model without a corresponding request.
- Use operation-specific validation for constraints that apply to a single
  operation. Keep shared objects compatible with existing consumers.
- Match PostgreSQL and Java numeric widths at the boundary. Verify the
  generated type, such as `Long` for the `int64` user ID in `userState.yaml`.
- Check controller annotations and application configuration when changes
  affect the runtime API description. Preserve supported Opal and Legacy
  response shapes, including existing compatibility details.

## Verification

```bash
./gradlew bundleOpenApi openApiGenerate compileJava
./gradlew integration --tests '<fully.qualified.AffectedContractTest>'
```

Inspect the bundled paths, names, and resolved references and the generated
interfaces and models. Test affected routes, validation, headers, and response
shapes. Check `/v3/api-docs` and Swagger UI when the published description
changes. The [publication workflow](../.github/workflows/publish-openapi.yaml)
uses [OpenAPIPublisherTest](../src/integrationTest/java/uk/gov/hmcts/reform/opal/openapi/OpenAPIPublisherTest.java)
to obtain the runtime specification on pushes to `master`.
