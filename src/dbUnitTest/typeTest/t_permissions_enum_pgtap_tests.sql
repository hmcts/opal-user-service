/**
 * OPAL Program
 *
 * MODULE      : t_permissions_enum_pgtap_tests.sql
 *
 * DESCRIPTION : Verify permission enum ordering and the values accepted and
 *               rejected by the role permission array.
 *
 * CHANGE HISTORY:
 *
 * Date        Author        Ticket        Nature of Change
 * ----------  ------------  ------------  ----------------------------------------
 * 10/12/2026  Chris Larkin  PO-11805      Initial pgTAP test suite.
 */

\set ON_ERROR_STOP on
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT plan(3);

WITH expected AS (
    SELECT ARRAY[
        'ACCOUNT_ENQUIRY', 'ACCOUNT_ENQUIRY_NOTES',
        'ACCOUNT_MAINTENANCE', 'ACCOUNT_MAINTENANCE_MINOR_CREDITOR',
        'ADD_ACCOUNT_ACTIVITY_NOTES', 'ADD_AND_REMOVE_PAYMENT_HOLD',
        'AMEND_PAYMENT_TERMS', 'AUTO_ENFORCEMENT',
        'CHECK_VALIDATE_DRAFT_ACCOUNTS', 'COLLECTION_ORDER', 'CONSOLIDATE',
        'CREATE_MANAGE_DRAFT_ACCOUNTS', 'CREATE_INTERFACE_FILES',
        'ENTER_ENFORCEMENT', 'OPERATIONAL_REPORT_BY_ENFORCEMENT',
        'OPERATIONAL_REPORT_BY_PAYMENTS', 'PROCESS_AND_ALLOCATE_PAYMENTS',
        'SEARCH_AND_VIEW_ACCOUNTS', 'VIEW_CREDITOR_BACS', 'VIEW_INTERFACE_FILES',
        'CREATE_MANAGE_DRAFT_CASEFILES', 'CHECK_VALIDATE_DRAFT_CASEFILES',
        'PUBLISH_FIXED_PENALTIES', 'VIEW_SUSPENSE_ITEMS', 'MANAGE_SUSPENSE_ITEMS',
        'MANAGE_ALTERNATE_PAYMENT_REFERENCES', 'UPLOAD_VARIANT_BANKING_FILES',
        'RM_SEARCH_AND_VIEW_ACCOUNTS', 'RM_ACCOUNT_MAINTENANCE',
        'RM_ADD_ACCOUNT_NOTES', 'RM_VIEW_CREDITOR_BANK_DETAILS'
    ]::text[] AS labels
)
SELECT is(
    (SELECT array_agg(e.enumlabel::text ORDER BY e.enumsortorder)
       FROM pg_catalog.pg_enum AS e
      WHERE e.enumtypid = 'public.t_permissions_enum'::regtype
        AND e.enumlabel::text = ANY (expected.labels)),
    expected.labels,
    'The existing and Account Details permissions retain their catalogue order'
)
FROM expected;

INSERT INTO public.roles (
    role_id, version_number, opal_domain_id, role_name, application_function_list
) VALUES (
    -11805, 1,
    (SELECT opal_domain_id FROM public.domain WHERE opal_domain_name = 'Maintenance'),
    'PO-11805 pgTAP fixture',
    ARRAY[
        'CREATE_MANAGE_DRAFT_CASEFILES', 'RM_SEARCH_AND_VIEW_ACCOUNTS',
        'RM_ACCOUNT_MAINTENANCE', 'RM_ADD_ACCOUNT_NOTES', 'RM_VIEW_CREDITOR_BANK_DETAILS'
    ]::public.t_permissions_enum[]
);

SELECT is(
    (SELECT application_function_list::text[]
       FROM public.roles
      WHERE role_id = -11805 AND version_number = 1),
    ARRAY[
        'CREATE_MANAGE_DRAFT_CASEFILES', 'RM_SEARCH_AND_VIEW_ACCOUNTS',
        'RM_ACCOUNT_MAINTENANCE', 'RM_ADD_ACCOUNT_NOTES', 'RM_VIEW_CREDITOR_BANK_DETAILS'
    ]::text[],
    'A role stores an existing permission alongside all four Account Details permissions'
);

SELECT throws_ok(
    $$UPDATE public.roles
         SET application_function_list = ARRAY['PO_11805_INVALID']::public.t_permissions_enum[]
       WHERE role_id = -11805 AND version_number = 1$$,
    '22P02', NULL,
    'A role rejects an unsupported permission label'
);

SELECT * FROM finish();
ROLLBACK;
