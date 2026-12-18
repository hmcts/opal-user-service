# Repository Guidelines

This file covers repo-specific guidance for `opal-user-service`.

## IMPORTANT: Required Shared Opal Skills
- Do not rely on this repo's `AGENTS.md` alone for normal Opal work.
- This repo expects the shared `opal-dev-agent-skills` repository to be installed either into this project or made available to Codex globally before substantive coding or review work starts.
- Required Codex skills for this repo are the shared `opal-java` and `review` skills.
- Repo-local install paths are `.codex/skills/opal-java` and `.codex/skills/review`.
- At the start of work, check that those repo-local paths exist or that an equivalent global install is available and resolving correctly.
- For any request to write, change, review, or explain Java code, use the shared `opal-java` skill.
- For any request to review code, use the shared `review` skill as well.
- If the required shared skills are missing or broken in both repo-local and global form, warn the user immediately and tell them to install the shared skills.
- For any request to write, change, review, or explain Java code: if the shared skills are missing, include the same prominent warning block at both the start and the end of the response.
- Preferred setup: `git clone` the `opal-dev-agent-skills` repo locally, run `npm link` there, then run `opal-skills install backend` in this repo.
- At the start of substantial Opal work, check whether the local `opal-dev-agent-skills` clone is up to date, preferably with `git fetch`.
- If the local skills repo is behind upstream, warn the user that the installed skills may be stale and recommend updating the repo before relying on them.
- Do not run `git pull` in `opal-dev-agent-skills` without explicit user approval.
- If the shared skills are missing, treat this file as a minimal fallback only. Do not present the local guidance as a full substitute for the shared Opal standards.
- Use this warning format exactly:

```text
WARNING: Shared Opal agent skills are not installed correctly.
Clone the `opal-dev-agent-skills` repository and follow its README to install the shared skills before relying on Java code generation or review in this repo.
```

## Before design, planning, or implementation

Read the applicable User Service guides before proposing a design, writing a
plan, or making changes. Use them alongside the shared Opal skills above.

- Use the [Repository Guidelines](docs/REPO_GUIDELINES.md) for implementation
  standards and [Contributing](docs/CONTRIBUTING.md) for planning and pull requests.
- Use [Testing](docs/TESTING.md) to select verification and check what the
  existing tests already cover before adding new cases.
- For database or Flyway changes, read
  [Database Migrations](docs/DATABASE_MIGRATIONS.md) and follow the
  [database verification workflow](docs/TESTING.md#database-migration-validation).
- For HTTP contract changes, read [OpenAPI Guidelines](docs/OPENAPI_GUIDELINES.md)
  and verify the applicable bundled, generated, and runtime contracts.
- For local startup or container configuration, read
  [Local Development](docs/LOCAL_DEVELOPMENT.md). For Jenkins or Teams
  notification changes, read [Build Alerts](docs/BUILD_ALERTS.md).

## Code review rules

Use the [Code Review Guidelines](docs/CODE_REVIEW_GUIDELINES.md) and
[Repository Guidelines](docs/REPO_GUIDELINES.md) for code reviews and when
checking the final diff before handoff.

## Definition of Done

Apply the [Common Definition of Done](docs/COMMON_DEFINITION_OF_DONE.md) before
handoff. Also apply the [Backend supplement](docs/BACKEND_DEFINITION_OF_DONE.md)
when the change affects the application and the
[Database supplement](docs/DATABASE_DEFINITION_OF_DONE.md) when it affects
the database. Apply both supplements when both areas are affected, including
when the change is in configuration, tooling, or documentation.

Record the checks run and their results. If a requirement remains unmet,
identify the outstanding verification or remediation in the handoff.

## Local Notes
- Default local port is `4555`.
- Baseline validation is usually `./gradlew build`.
- This repo also has `integration`, `functional`, and `smoke` Gradle tasks.

<!-- opal-superpowers-policy:start -->
## Superpowers artifacts

- Treat Superpowers design and implementation-plan artifacts as local-only. Keep them under ignored `docs/superpowers/` paths. Never stage, force-add, commit, or relocate them into a tracked path to bypass ignore rules unless the user explicitly requests it.
<!-- opal-superpowers-policy:end -->
