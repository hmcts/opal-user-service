# Agent Definition of Done – Backend Supplement

## Applicability

Every change must satisfy the
[Common Definition of Done](COMMON_DEFINITION_OF_DONE.md). This supplement also
applies when a change affects backend or application concerns. A change that
also affects database concerns must also satisfy the
[Database Definition of Done](DATABASE_DEFINITION_OF_DONE.md).

## Scope and correctness

- [ ] Applicable success, validation, empty, error, authentication,
  authorisation, and startup paths are handled.
- [ ] Changes to roles, membership or permissions preserve the intended user
  and business-unit scope. Consider cached state and synchronisation where
  either affects the result seen by callers.

## Verification

- [ ] Applicable integration, functional, and smoke scenarios have verification
  evidence as described in [Testing](TESTING.md).
- [ ] Relevant tests and Checkstyle checks pass for Java changes.
- [ ] Opal and Legacy modes and feature-flag states are verified where affected.

## HTTP, configuration, and operations

- [ ] Applicable request, response, validation, error, authentication and
  authorisation behaviour is verified against the
  [OpenAPI contract](OPENAPI_GUIDELINES.md).
- [ ] Applicable `/`, `/health`, and `/prometheus` behaviour is preserved and
  verified.
- [ ] Logging is useful and does not expose secrets, credentials, tokens,
  personal data, or sensitive payloads.
