### Jira link

<!-- Provide the supplied Jira key and link, or explain why this work has no Jira ticket. -->

### Change description

<!-- Map each applicable Acceptance Criterion or agreed outcome to the change and its verification. -->

### Testing done

<!-- List exact commands, results, environments, manual scenarios, and checks skipped with reasons. -->

### Human verification and limitations

<!-- For each outstanding check, give the scenario, required setup, and expected result. Include known limitations and follow-up. -->

### Breaking change

<!-- Describe breaking, migration, configuration, compatibility, deployment-order, rollout, rollback, or operational impact. -->

### Security Vulnerability Assessment

<!-- Describe the assessment and any CVE suppression, its rationale, expiry, and mitigating controls. -->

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
