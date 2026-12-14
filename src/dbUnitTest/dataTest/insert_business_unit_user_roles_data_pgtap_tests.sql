/**
 * OPAL Program
 *
 * MODULE      : insert_business_unit_user_roles_data_pgtap_tests.sql
 * DESCRIPTION : Verify BU44 Account Details grants, effective access, retry and preservation.
 *
 * CHANGE HISTORY:
 * Date        Author        Ticket     Nature of Change
 * ----------  ------------  ---------  --------------------------------------
 * 10/12/2026  Chris Larkin  PO-12774   Initial pgTAP test suite.
 */

\set ON_ERROR_STOP on
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT plan(14);

-- -----------------------------------------------------------------------------
-- Scenario: Flyway has assigned the four Account Details roles in BU44.
-- Setup: Compare the two memberships and their grants with the four agreed user-role pairs.
--        Read permissions from the latest stored version of each role.
-- Expected: Each pair occurs once. Each role supplies its agreed Account Details permissions.
--           The bank viewer and note creator each supply only their named permission.
-- -----------------------------------------------------------------------------
CREATE TEMP VIEW expected (token, role_name, permissions) AS VALUES
    ('opal-test', 'TEST ONLY - RM Account Maintenance', ARRAY['RM_SEARCH_AND_VIEW_ACCOUNTS','RM_ACCOUNT_MAINTENANCE']),
    ('opal-test', 'TEST ONLY - RM Creditor Bank Details Viewer', ARRAY['RM_VIEW_CREDITOR_BANK_DETAILS']),
    ('opal-test', 'TEST ONLY - RM Account Note Creator', ARRAY['RM_ADD_ACCOUNT_NOTES']),
    ('opal-test-10', 'TEST ONLY - RM Account Enquiry', ARRAY['RM_SEARCH_AND_VIEW_ACCOUNTS']);
CREATE TEMP VIEW labels AS SELECT DISTINCT unnest(permissions) AS permission FROM expected;
CREATE TEMP VIEW latest AS SELECT DISTINCT ON (role_id) * FROM public.roles ORDER BY role_id, version_number DESC;
CREATE TEMP VIEW members AS
SELECT u.token_name::text AS token, b.business_unit_user_id
FROM public.business_unit_users b JOIN public.users u USING (user_id)
WHERE b.business_unit_id = 44 AND (u.user_id,u.token_name) IN ((500000000,'opal-test'),(500000009,'opal-test-10'));
CREATE TEMP TABLE pairs AS
SELECT e.*, m.business_unit_user_id, r.role_id
FROM expected e JOIN members m USING (token) JOIN latest r ON r.role_name = e.role_name
JOIN public.domain d USING (opal_domain_id) WHERE d.opal_domain_name = 'Maintenance';
CREATE TEMP VIEW grants AS
SELECT m.token, r.role_id, p::text AS permission
FROM members m JOIN public.business_unit_user_roles a USING (business_unit_user_id)
JOIN latest r USING (role_id) CROSS JOIN LATERAL unnest(r.application_function_list) AS f(p);

SELECT bag_eq($$SELECT p.token,p.role_name FROM pairs p JOIN public.business_unit_user_roles a
                USING (business_unit_user_id,role_id)$$,
              $$SELECT token,role_name FROM expected$$, 'Each required BU44 assignment exists exactly once');
SELECT bag_eq($$SELECT p.token,p.role_name,g.permission FROM pairs p JOIN grants g USING (token,role_id)
                WHERE g.permission IN (SELECT permission FROM labels)
                   OR p.role_name IN ('TEST ONLY - RM Account Note Creator','TEST ONLY - RM Creditor Bank Details Viewer')$$,
              $$SELECT token,role_name,unnest(permissions) FROM expected$$, 'Correct grant sources and standalone roles');

-- -----------------------------------------------------------------------------
-- Scenario: Effective Account Details access is specific to the user and business unit.
-- Setup: Give opal-test-10 bank viewing in BU65 and opal-test an additional Enquiry grant in BU44.
-- Expected: In BU44, opal-test has all four permissions. For opal-test-10, Enquiry is the sole
--           source of Account Details access and grants only search and view.
-- -----------------------------------------------------------------------------
INSERT INTO public.business_unit_user_roles (business_unit_user_id,role_id)
VALUES (
    (SELECT business_unit_user_id FROM public.business_unit_users WHERE user_id=500000009 AND business_unit_id=65),
    (SELECT role_id FROM pairs WHERE role_name='TEST ONLY - RM Creditor Bank Details Viewer')
), (
    (SELECT business_unit_user_id FROM members WHERE token='opal-test'),
    (SELECT role_id FROM pairs WHERE role_name='TEST ONLY - RM Account Enquiry')
) ON CONFLICT (business_unit_user_id,role_id) DO NOTHING;

SELECT bag_eq($$SELECT DISTINCT token,permission FROM grants WHERE permission IN (SELECT permission FROM labels)$$,
              $$SELECT DISTINCT token,unnest(permissions) FROM expected$$, 'Exact effective Account Details profiles');
SELECT bag_eq($$SELECT DISTINCT role_id FROM grants WHERE token='opal-test-10' AND permission IN (SELECT permission FROM labels)$$,
              $$SELECT role_id FROM pairs WHERE token='opal-test-10'$$, 'Enquiry is the only read-only grant source');

-- -----------------------------------------------------------------------------
-- Scenario: All four required assignments are missing.
-- Setup: Keep the extra grants from the previous scenario. Remove the four required pairs,
--        snapshot the remaining rows and replay the actual Flyway file.
-- Expected: Exactly four pairs are added with sequence-generated IDs. Every earlier grant keeps its ID.
-- -----------------------------------------------------------------------------
SELECT pg_read_file('/tmp/opal-db-migrations/data/nle/V1_90__insert_business_unit_user_roles_data.sql') AS candidate \gset
DELETE FROM public.business_unit_user_roles a USING pairs p
WHERE (a.business_unit_user_id,a.role_id) = (p.business_unit_user_id,p.role_id);
CREATE TEMP TABLE before_run AS TABLE public.business_unit_user_roles;
CREATE TEMP VIEW added AS TABLE public.business_unit_user_roles EXCEPT ALL TABLE before_run;
CREATE TEMP VIEW removed AS TABLE before_run EXCEPT ALL TABLE public.business_unit_user_roles;
CREATE TEMP VIEW changed AS TABLE added UNION ALL TABLE removed;

-- Snapshot the source tables once and compare their rows after replay.
CREATE TEMP VIEW source_rows (relation, row_data) AS
    SELECT 'users', to_jsonb(u) FROM public.users u
    UNION ALL SELECT 'business_units', to_jsonb(b) FROM public.business_units b
    UNION ALL SELECT 'business_unit_users', to_jsonb(m) FROM public.business_unit_users m
    UNION ALL SELECT 'roles', to_jsonb(r) FROM public.roles r
    UNION ALL SELECT 'domain', to_jsonb(d) FROM public.domain d;
CREATE TEMP TABLE original_sources AS TABLE source_rows;

SELECT nextval('public.business_unit_user_role_id_seq') AS previous_id \gset
SELECT lives_ok(:'candidate', 'Four missing assignments can be applied');
SELECT bag_eq('SELECT business_unit_user_id,role_id FROM added',
              'SELECT business_unit_user_id,role_id FROM pairs', 'Exactly the four required pairs added');
SELECT is_empty('TABLE removed', 'All earlier grants retain their IDs, including unrelated and other-BU grants');
SELECT ok((SELECT bool_and(business_unit_user_role_id BETWEEN :previous_id + 1
                           AND currval('public.business_unit_user_role_id_seq')) FROM added),
          'The four additions have sequence-generated IDs');

-- -----------------------------------------------------------------------------
-- Scenario: The read-only user already has Enquiry when the migration runs.
-- Setup: Keep the Enquiry row from the previous replay. Remove only the three required opal-test grants.
-- Expected: Only those three grants are added. The existing Enquiry row and all earlier grant IDs are preserved.
-- -----------------------------------------------------------------------------
DELETE FROM public.business_unit_user_roles a USING pairs p
WHERE (a.business_unit_user_id,a.role_id) = (p.business_unit_user_id,p.role_id) AND p.token='opal-test';
TRUNCATE before_run;
INSERT INTO before_run TABLE public.business_unit_user_roles;
SELECT lives_ok(:'candidate', 'Enquiry already exists');
SELECT bag_eq('SELECT business_unit_user_id,role_id FROM added',
              $$SELECT business_unit_user_id,role_id FROM pairs WHERE token='opal-test'$$, 'Only three missing pairs added');
SELECT is_empty('TABLE removed', 'The existing Enquiry assignment and all earlier IDs survive');

-- -----------------------------------------------------------------------------
-- Scenario: The migration runs again with all four assignments present.
-- Setup: Snapshot the complete grant rows left by the previous replay, then rerun the same file.
-- Expected: Zero grant rows change, including their assignment IDs.
-- -----------------------------------------------------------------------------
TRUNCATE before_run;
INSERT INTO before_run TABLE public.business_unit_user_roles;
SELECT lives_ok(:'candidate', 'The migration can run again');
SELECT is_empty('TABLE changed', 'Retry changes zero grant rows');

-- -----------------------------------------------------------------------------
-- Scenario: The assignment migration preserves its source data across all three replays.
-- Setup: Compare the current source rows with the snapshot taken before the first replay.
-- Expected: Users, business units, memberships, roles and domains still contain exactly the original rows.
-- -----------------------------------------------------------------------------
SELECT is_empty($$SELECT 1 FROM ((TABLE original_sources EXCEPT ALL TABLE source_rows)
                       UNION ALL (TABLE source_rows EXCEPT ALL TABLE original_sources)) AS differences$$,
                'All users, units, memberships, role definitions and domains are preserved');
SELECT * FROM finish();
ROLLBACK;
