# Repository instructions

Opal User Service is a Java 21 Spring Boot service for user state, permissions,
and role mappings in Opal and Legacy modes. The default local port is `4555`.
Management endpoints include `/health` and `/prometheus`.

## Guidance adoption cutoff

Apply this guidance, including the Definitions of Done, migration headers and
DB-04 evidence rules, to pull requests opened after the User Service guidance
alignment merges. Pull requests already open at that point follow their
previously agreed standards and scope.

## Master protection and branch upstream safety

- Create feature and stacked branches with `--no-track`. Keep commits, merges,
  and pushes off `master`.
- Before any pull or push, verify the current branch with
  `git branch --show-current` and its upstream with
  `git rev-parse --abbrev-ref '@{upstream}'`. An unset upstream is expected
  for a new local feature branch. If a feature branch tracks `origin/master`,
  stop and resolve the tracking configuration before pulling, pushing, or syncing.
- Push only on explicit request, using a fully specified remote destination
  whose branch matches the local feature branch. Avoid plain `git push` and
  IDE or GUI sync actions. Selecting a PR base requires no local upstream.

## Before design, planning, or implementation

- Inspect `git status` and preserve unrelated work. Use a dedicated branch
  when branch creation is part of the workflow.
- Read the supplied ticket and Acceptance Criteria or establish the agreed
  outcomes for work without a ticket. Follow
  [design and planning evidence](docs/CONTRIBUTING.md#design-and-planning-evidence).
- Read the applicable [repository standards](docs/REPO_GUIDELINES.md),
  [testing guide](docs/TESTING.md),
  [database guidance](docs/DATABASE_MIGRATIONS.md),
  [OpenAPI guidance](docs/OPENAPI_GUIDELINES.md), and
  [review guidelines](docs/CODE_REVIEW_GUIDELINES.md) before designing,
  planning, or implementing. Resolve material differences between the
  supplied evidence, current implementation baseline, and repository standards.
- Before adding tests, check what existing coverage proves. Decide whether
  to update a case or add one. [Choosing test coverage](docs/TESTING.md#choosing-test-coverage)

## Always

- Keep changes focused and follow maintained patterns. Preserve supported
  behaviour and update relevant tests and documentation.
- Keep secrets, credentials, tokens, and personal data out of code,
  configuration, logs, fixtures, drafts, and verification evidence.
- Treat applied and base-branch Flyway migrations as immutable. Follow
  [version allocation](docs/DATABASE_MIGRATIONS.md#naming-and-version-allocation)
  and [DB-04 evidence rules](docs/DATABASE_MIGRATIONS.md#db-04-migration-specific-boundary-contract).
- Keep dependency changes within the agreed scope. Force-add an ignored file
  only with explicit approval for that file.
- Keep Superpowers drafts in ignored `docs/superpowers/` paths and
  preserve existing tracked design and plan history.
  [Planning files and worktrees](docs/CONTRIBUTING.md#planning-files-and-worktrees)

## Agent execution

- Use the repository and materials supplied by the requester for ticket and
  design evidence. Jira and Confluence lookups and connector discovery,
  suggestions, or installation are outside the repository workflow.
- Use only Jira ticket keys explicitly supplied by the requester, including
  story and epic keys. Record missing evidence and continue independent work.
- Keep agent outputs local, including LLD drafts, ticket text, PR drafts, and
  verification evidence. Publication is a manual handoff. Where an Acceptance
  Criterion requires publication, record it as pending until the requester
  supplies evidence of publication and any required verification.
- Preserve the agreed objective, constraints, decisions, and approvals across
  follow-ups. Resolve routine reversible choices within scope and raise
  decisions that materially affect correctness, scope, risk, or commitments.
- Reuse approval for the same action and consequences. Check the requester's
  instructions before pausing at a task-specific skill approval gate.
- Use a relevant available skill where applicable. Apply the tracked repository
  standards during design, implementation, and review, including work using a
  skill. Carry the verified baseline, scope, and unresolved decisions into
  worktrees and authorised delegated work.

## Commands

- `./gradlew test` and `./gradlew integration` for focused suites.
- `./gradlew dbUnitTest` to verify the existing Draft Casefiles database tests.
  [Existing pgTAP suite](docs/TESTING.md#existing-pgtap-suite)
- See [baseline and focused commands](docs/TESTING.md#baseline-and-focused-commands)
  for the build and coverage commands and their database task exclusion.
- `./gradlew functionalOpal`, `./gradlew functionalOpalToggle`,
  `./gradlew functional`, and `./gradlew smoke` against an appropriate service.
- `./gradlew checkstyleMain` for Java style.
- `./gradlew bootRun` for startup against configured dependencies.

For Java changes, run relevant tests and `./gradlew checkstyleMain` unless
the requester explicitly asks to skip it. For cross-cutting changes, use
integration tests or a startup check that exercises the affected behaviour.
[Testing](docs/TESTING.md) · [Local development](docs/LOCAL_DEVELOPMENT.md)

## Review and handoff

- Use the [review guidelines](docs/CODE_REVIEW_GUIDELINES.md) and
  [repository standards](docs/REPO_GUIDELINES.md). Report concrete defects
  using impact-based severity and the smallest useful line ranges.
- Review the final diff, resolve blocking findings, and repeat affected checks.
  Record exact commands and results, reasons for skipped checks, and applicable
  configuration, migration, compatibility, and operational implications.
- For database and routine changes, follow
  [migration validation](docs/TESTING.md#database-migration-validation) and
  [routine LLD guidance](docs/DATABASE_MIGRATIONS.md#routine-lld-documentation).

## Definition of Done

Every change covered by the adoption cutoff follows the
[Common Definition of Done](docs/COMMON_DEFINITION_OF_DONE.md).
Add the [Backend supplement](docs/BACKEND_DEFINITION_OF_DONE.md) for changes
affecting backend or application behaviour and the
[Database supplement](docs/DATABASE_DEFINITION_OF_DONE.md) for changes
affecting database concerns. Apply both supplements to mixed changes. Determine
applicability from the affected behaviour and contracts, including when the
changed files are documentation, build, CI, deployment, or tooling files.

Every applicable agent-executable criterion must pass. Record a reason for each
item marked **Not applicable**. When a criterion remains unmet, report
**Not Agent Complete** with the outstanding work and required remediation.
