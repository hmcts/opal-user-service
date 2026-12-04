# Build alerts

The [master build workflow](../.github/workflows/teams-master-alert.yml)
receives completed regular Jenkins master statuses. The Builds channel receives
completed results. By default, Alerts receives failures and aborts, including
rebuilds of unchanged code, and the latest green recovery. Recovery appears as
`RECOVERED`, a consecutive failure as `NOT FIXED`, and an abort as `ABORTED`.
Set `OPAL_MASTER_ALERT_REPORT_ALL_BUILDS=true` to send every completed result
to both channels. The default applies to missing or invalid values.
[Master alert script](../bin/ci/teams-master-alert.py)

[Nightly Jenkins](../Jenkinsfile_nightly) dispatches its final result separately
from the regular master status.
The [nightly workflow](../.github/workflows/teams-nightly-alert.yml) reports
the dispatched result to the Opal Nightly Builds channel.

The workflows take webhook URLs from their corresponding repository secrets.

- `OPAL_MASTER_ALERT_TEAMS_WEBHOOK`
- `OPAL_MASTER_BUILDS_TEAMS_WEBHOOK`
- `OPAL_NIGHTLY_BUILDS_TEAMS_WEBHOOK`

For a missing alert, check the Jenkins result and matching GitHub Actions run.
For nightly dispatch, check whether Jenkins established its GitHub credential.
If the Action reports delivery, check the Teams workflow run for the card.
