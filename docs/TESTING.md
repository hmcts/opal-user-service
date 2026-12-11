# Testing

## pgTAP file headers

Start each new or amended pgTAP suite with an `OPAL Program` header. Use the
SQL filename for `MODULE`, describe the behaviour covered in `DESCRIPTION`,
and record the date, confirmed human author, Jira ticket and change summary
in `CHANGE HISTORY`. For agent-assisted work, confirm the responsible
developer's name if it is unknown.

```sql
/**
 * OPAL Program
 *
 * MODULE      : <test_filename.sql>
 *
 * DESCRIPTION : <behaviour covered by this suite>
 *
 * CHANGE HISTORY:
 *
 * Date        Author        Ticket        Nature of Change
 * ----------  ------------  ------------  ----------------------------------------
 * DD/MM/YYYY  <human name>  <Jira key>    Initial pgTAP test suite.
 */
```

Use the initial entry for a new suite. For an amendment, preserve the existing
history and append an entry describing the coverage change. If an amended
suite lacks a header, use verified Git or ticket history and flag any unknown
details. Existing suites only need a header when they are next amended.
