# Agent Definition of Done – Backend Supplement

## Applicability

Changes covered by the [adoption cutoff](../AGENTS.md#guidance-adoption-cutoff)
follow the
[Common Definition of Done](COMMON_DEFINITION_OF_DONE.md). This supplement also
applies when a change affects backend or application concerns. A change that
also affects database concerns must also satisfy the
[Database Definition of Done](DATABASE_DEFINITION_OF_DONE.md).

## Scope and correctness

- [ ] Applicable success, validation, empty, error, authentication,
  authorisation, and startup paths are handled.

## Verification

- [ ] Applicable integration, functional, and smoke scenarios have automated or
  manual verification evidence.
- [ ] Relevant tests and `./gradlew checkstyleMain` pass for Java changes,
  subject to the requester exception in [AGENTS.md](../AGENTS.md).
- [ ] Verify Opal and Legacy modes where both are affected.

## HTTP, configuration, and operations

- [ ] Applicable request, response, validation, error, authentication,
  authorisation, and OpenAPI behaviour is verified.
- [ ] Applicable `/`, `/health`, and `/prometheus` behaviour is preserved and
  verified.
- [ ] Logging supports diagnosis and protects secrets, credentials, tokens,
  personal data, and sensitive payloads.
