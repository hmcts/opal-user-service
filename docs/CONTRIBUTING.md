# Contributing

Use this guide with the [Common Definition of Done](COMMON_DEFINITION_OF_DONE.md)
and every applicable [backend](BACKEND_DEFINITION_OF_DONE.md) or
[database](DATABASE_DEFINITION_OF_DONE.md) supplement. See the
[adoption cutoff](../AGENTS.md#guidance-adoption-cutoff) for applicability.

## Design and planning evidence

- Confirm the supplied ticket and Acceptance Criteria or the agreed outcomes
  for unticketed work. Record the intended base, inspected revisions, relevant
  local changes, and material drift since earlier design or planning.
- Read the applicable implementation, testing, database, OpenAPI, and review
  guidance. Check the design and plan against the current baseline, applicable
  Definitions of Done, and available verification mechanisms.
- Map each applicable criterion and material repository requirement to its
  design decision, implementation task, verification, and delivery evidence.
  Record evidence conflicts and unresolved decisions with their sources.
- Identify the scope and ownership of any backend, API, database, or consumer
  dependency found during planning. Carry the same evidence and constraints
  into implementation, review, and any isolated worktree.

### Required prerequisite delivery

When a required capability is missing, include an authorised enabling task or
reference a separately scoped work package. State the affected criterion,
current evidence and capability gap, responsible role and assignment status,
deliverables, supported or proposed interfaces, delivery order, and acceptance
checks. Include how the consumer will integrate and verify the capability.

Continue independent work where possible. Keep the full delivery plan pending
when a mandatory prerequisite has no executable route. Reconcile the actual
delivered revision and rerun consumer checks before claiming completion.

## Planning files and worktrees

Before creating a worktree, record the target repository and verified base
revision. Carry the approved scope, requirements, and outstanding decisions
into that worktree and preserve unrelated work in the original checkout.

Keep Superpowers design and implementation drafts under ignored
`docs/superpowers/specs/` or `docs/superpowers/plans/`. Preserve any existing
tracked design history. Keep credentials out of drafts and review evidence.
Follow the local-only delivery policy for LLD drafts, ticket text, PR drafts,
and evidence. [Agent execution](../AGENTS.md#agent-execution)

## Branches and commits

Use the supplied Jira key for ticketed branches, with an environment prefix
where required, such as `codex/PO-1234`. Use a short kebab-case name for
unticketed maintenance. Follow the
[branch safety rules](../AGENTS.md#master-protection-and-branch-upstream-safety).

When committing, use Conventional Commits with
`<type>(<optional-scope>): <imperative summary>`. Use `feat`, `fix`, `test`,
`docs`, `refactor`, `chore`, or `ci`. Keep the subject within 72 characters
and free of sensitive information.

## Pull requests and evidence

Prepare local PR copy using the template below. Include the supplied Jira link
for ticketed work. For unticketed work, state the agreed outcome and why there
is no ticket. Map each outcome to implementation and verification evidence.
Record exact checks, manual scenarios, environments, results, and gaps.

## Review and QA

Complete the applicable [review checks](CODE_REVIEW_GUIDELINES.md), resolve
validated blocking findings, and repeat affected checks. Obtain at least two
reviewer approvals before merging and QA sign-off where the ticket or release
process requires it. For mixed application and test changes, record the
[manual QA ownership check](CODE_REVIEW_GUIDELINES.md#mixed-application-and-test-changes).

## Pull request template

Keep the headings and checklist aligned with the
[GitHub pull request template](../.github/PULL_REQUEST_TEMPLATE.md).

### Jira link

Provide the supplied Jira key and link, or explain why this work has no Jira ticket.

### Change description

Map each applicable Acceptance Criterion or agreed outcome to the change and its verification.

### Testing done

List exact commands, results, environments, manual scenarios, and checks skipped with reasons.

### Human verification and limitations

For each outstanding check, give the scenario, required setup, and expected result. Include known limitations and follow-up.

### Breaking change

Describe breaking, migration, configuration, compatibility, deployment-order, rollout, rollback, or operational impact.

### Security Vulnerability Assessment

Describe the assessment and any CVE suppression, its rationale, expiry, and mitigating controls.

### Checklist

- [ ] Applicable Acceptance Criteria or agreed outcomes are addressed and mapped to evidence.
- [ ] Commits follow the contribution convention.
- [ ] Documentation is updated where needed.
- [ ] Tests cover the affected behaviour where needed.
- [ ] Applicable database changes include DB-04 evidence from repeatable
  direct PostgreSQL checks or a justified no-assertion decision. Record
  applicable fresh and upgrade results and unverified scenarios.
- [ ] Testing evidence is complete, including relevant checks skipped.
- [ ] Human verification, limitations, assumptions, and follow-up work are disclosed.
- [ ] Agent review is complete, blocking findings are resolved, and affected checks were repeated.
- [ ] A security assessment is included.
- [ ] Breaking changes are described.
- [ ] Flyway, configuration, deployment, or operational impact is described.
- [ ] Sensitive-data handling has been reviewed.
