/**
 * OPAL Program
 *
 * MODULE      : insert_roles_data_pgtap_tests.sql
 * DESCRIPTION : Verify the four non-live Maintenance roles, generated IDs,
 *               preservation of existing roles and grants, and atomic failure.
 *
 * CHANGE HISTORY:
 * Date        Author        Ticket     Nature of Change
 * ----------  ------------  ---------  --------------------------------------
 * 10/12/2026  Chris Larkin  PO-11774   Initial pgTAP test suite.
 */

\set ON_ERROR_STOP on
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT plan(9);

-- Scenario: Verify the role definitions after the full non-live Flyway chain.
-- Setup: Declare the approved matrix independently of the migration.
-- Expected: Each name occurs once in Maintenance with version 1 and its exact array.
CREATE TEMP TABLE expected_roles (
    role_name text PRIMARY KEY,
    version_number bigint NOT NULL,
    permissions text[] NOT NULL
);
INSERT INTO expected_roles VALUES
    ('TEST ONLY - RM Account Enquiry', 1, ARRAY['RM_SEARCH_AND_VIEW_ACCOUNTS']),
    ('TEST ONLY - RM Account Maintenance', 1, ARRAY['RM_SEARCH_AND_VIEW_ACCOUNTS', 'RM_ACCOUNT_MAINTENANCE']),
    ('TEST ONLY - RM Creditor Bank Details Viewer', 1, ARRAY['RM_VIEW_CREDITOR_BANK_DETAILS']),
    ('TEST ONLY - RM Account Note Creator', 1, ARRAY['RM_ADD_ACCOUNT_NOTES']);

CREATE TEMP VIEW target_rows AS
SELECT r.*
FROM public.roles r
JOIN public.domain d USING (opal_domain_id)
JOIN expected_roles e ON e.role_name = r.role_name
WHERE d.opal_domain_name = 'Maintenance';

CREATE TEMP VIEW target_contract AS
SELECT role_name::text AS role_name, version_number, application_function_list::text[] AS permissions
FROM target_rows;

SELECT bag_eq('SELECT * FROM target_contract', 'SELECT * FROM expected_roles',
              'Flyway installed exactly the four version-1 Maintenance roles and permission arrays');

-- Scenario: Apply the real seed to a populated database with a same-name Fines role.
-- Setup: Move the original names aside temporarily. Their IDs and grants remain valid.
-- Expected: The only additions are the four approved rows with sequence-generated IDs.
UPDATE public.roles r
SET role_name = 'PO-11774 fixture ' || r.role_id::text
FROM target_rows t
WHERE (r.role_id, r.version_number) = (t.role_id, t.version_number)
  AND t.version_number = 1;

INSERT INTO public.roles (version_number, opal_domain_id, role_name, application_function_list)
SELECT 1, d.opal_domain_id, 'TEST ONLY - RM Account Enquiry', ARRAY[]::public.t_permissions_enum[]
FROM public.domain d
WHERE d.opal_domain_name = 'Fines'
  AND NOT EXISTS (
      SELECT 1 FROM public.roles r
      WHERE r.opal_domain_id = d.opal_domain_id AND r.role_name = 'TEST ONLY - RM Account Enquiry'
        AND r.version_number = 1
  );

CREATE TEMP TABLE roles_before AS TABLE public.roles;
CREATE TEMP TABLE grants_before AS TABLE public.business_unit_user_roles;
CREATE TEMP TABLE allocation AS SELECT nextval('public.role_id_seq') AS marker;
CREATE TEMP TABLE candidate AS
SELECT pg_read_file('/tmp/opal-db-migrations/data/nle/V1_89__insert_roles_data.sql') AS body;

SELECT lives_ok((SELECT body FROM candidate), 'The actual migration inserts into a populated database');
SELECT bag_eq('SELECT * FROM target_contract', 'SELECT * FROM expected_roles',
              'Replaying the candidate on missing roles produces the exact approved matrix');
SELECT bag_eq('SELECT role_id FROM target_rows',
              'SELECT generate_series(marker + 1, marker + 4) FROM allocation',
              'The four new IDs are the next four values from the role sequence');
SELECT bag_eq('SELECT * FROM public.roles EXCEPT ALL SELECT * FROM target_rows', 'SELECT * FROM roles_before',
              'Every pre-existing role row is preserved, including the same-name Fines role');
SELECT bag_eq('SELECT * FROM public.business_unit_user_roles', 'SELECT * FROM grants_before',
              'Every pre-existing business unit user assignment is preserved');

-- Scenario: The fourth candidate name already exists with different permissions.
-- Setup: Keep that version-1 key and remove the other three new rows inside this fixture.
-- Expected: PostgreSQL rejects the real INSERT and leaves the complete role and grant data intact.
DELETE FROM public.roles r USING target_rows t
WHERE (r.role_id, r.version_number) = (t.role_id, t.version_number)
  AND t.role_name <> 'TEST ONLY - RM Account Note Creator';
UPDATE public.roles r SET application_function_list = ARRAY[]::public.t_permissions_enum[]
FROM target_rows t
WHERE (r.role_id, r.version_number) = (t.role_id, t.version_number)
  AND t.role_name = 'TEST ONLY - RM Account Note Creator';

CREATE TEMP TABLE roles_before_conflict AS TABLE public.roles;
SELECT throws_ok((SELECT body FROM candidate), '23505', NULL,
                 'The conflicting Maintenance role causes a unique-key violation');
SELECT bag_eq('SELECT * FROM public.roles', 'SELECT * FROM roles_before_conflict',
              'Conflict leaves the original row intact and inserts none of the other three');
SELECT bag_eq('SELECT * FROM public.business_unit_user_roles', 'SELECT * FROM grants_before',
              'Conflict preserves every assignment row');

SELECT * FROM finish();
ROLLBACK;
