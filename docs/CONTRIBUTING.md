# Contributing

Use this guide for changes to Opal User Service. Follow the
[repository instructions](../AGENTS.md), the
[Repository Guidelines](REPO_GUIDELINES.md), and the applicable
[Definition of Done](COMMON_DEFINITION_OF_DONE.md).

## Design and planning evidence

For ticketed work, map each applicable acceptance criterion to the proposed
change and its verification. For maintenance without a ticket, record the
agreed outcome and the checks that demonstrate it. Use a lightweight plan for
a small change. For a change to an API, permission, database contract, or
deployment flow, record the affected callers, relevant modes, compatibility
requirements and rollout sequence.

Keep Superpowers design and implementation plans under ignored
`docs/superpowers/` paths as required by [AGENTS.md](../AGENTS.md).
Keep any evidence needed by reviewers in the ticket or pull request.

### Required prerequisite delivery

Identify work that must land before the change can be verified or deployed.
For each required dependency, record the owner, linked work, delivery order
and expected evidence. Examples include a shared-library release, a migration
in another component, a LaunchDarkly flag or permission setup in a target
environment. Describe any verification that still depends on that work.

## Branches and commits

- Normally branch from current `master`. Use a short descriptive name with
  the Jira key when applicable, such as `PO-1234-update-user-state`.
- Keep changes and commits focused. Write commit messages that explain the
  change and organise intermediate edits into logical commits before review.
- For Flyway changes, compare versions with current `master` and inspect
  reference updates after any migration renumbering. Follow
  [Database Migrations](DATABASE_MIGRATIONS.md#naming-and-version-allocation).
- Use the `disable_migration_update` label on fork pull requests. The Flyway
  workflow requires it to select check-only mode, including for PRs without
  migration changes.

## Pull requests

Use the [pull request template](../.github/PULL_REQUEST_TEMPLATE.md) and
cover the relevant points below.

- The Jira or issue link and a summary of the behaviour changed.
- Testing evidence and any checks still pending. Use [Testing](TESTING.md)
  to choose suites.
- Breaking changes, including effects on API clients, user and role data,
  or deployment compatibility.
- Relevant migration locations, configuration or flag changes, release
  sequencing and recovery steps.
- Relevant security and privacy impact, including authentication,
  authorisation, exposure of user data, dependency changes or suppressions.
  Use redacted or synthetic evidence.

## Review and QA

Review the final diff using the [Code Review Guidelines](CODE_REVIEW_GUIDELINES.md).
Re-run affected checks after fixes and link the resulting CI or test
evidence. Describe any remaining manual verification with its environment,
setup and expected outcome. Keep token values, real user data, role-mapping
files and other sensitive inputs out of logs, attachments and PR text.
