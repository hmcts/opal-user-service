/**
* CGI OPAL Program
*
* MODULE      : t_permissions_enum_pgtap_tests.sql
*
* DESCRIPTION : Verify the Write Off permission and non-live Fines role.
*
* VERSION HISTORY:
*
* Date          Author           Version     Nature of Change
* ----------    -------------    --------    ----------------------------------------------------------------------------
* 16/12/2026    Declan Clarke  1.0         PO-12494 / PO-3456 Add pgTAP coverage for the Write Off permission and role.
*
**/

\set ON_ERROR_STOP on
BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT plan(5);

SELECT results_eq(
    $$SELECT r.application_function_list
        FROM public.v_current_roles r
        JOIN public.domain d ON d.opal_domain_id = r.opal_domain_id
       WHERE d.opal_domain_name = 'Fines' AND r.role_name = 'TEST ONLY - Write Off'$$,
    $$VALUES (ARRAY['WRITE_OFF']::public.t_permissions_enum[])$$,
    'Exactly one current Fines Write Off test role grants only WRITE_OFF'
);

INSERT INTO public.roles (
    role_id, version_number, opal_domain_id, role_name, application_function_list
) VALUES (
    -12494, 1,
    (SELECT opal_domain_id FROM public.domain WHERE opal_domain_name = 'Fines'),
    'PO-12494 pgTAP fixture',
    ARRAY['SEARCH_AND_VIEW_ACCOUNTS', 'WRITE_OFF']::public.t_permissions_enum[]
);

SELECT is(
    (SELECT application_function_list FROM public.roles WHERE role_id = -12494 AND version_number = 1),
    ARRAY['SEARCH_AND_VIEW_ACCOUNTS', 'WRITE_OFF']::public.t_permissions_enum[],
    'A role stores WRITE_OFF alongside an existing permission'
);

SELECT throws_ok(
    $$UPDATE public.roles
         SET application_function_list = ARRAY['WRITE_OFF', 'PO_12494_INVALID']::public.t_permissions_enum[]
       WHERE role_id = -12494 AND version_number = 1$$,
    '22P02', NULL,
    'A role still rejects an unsupported permission label'
);

CREATE TEMP TABLE roles_before_replay AS TABLE public.roles;
CREATE TEMP TABLE assignments_before_replay AS TABLE public.business_unit_user_roles;

\i /tmp/opal-db-migrations/data/nle/V1_92__insert_write_off_test_role.sql

SELECT set_eq(
    'TABLE public.roles', 'TABLE roles_before_replay',
    'Replaying the role migration preserves all role versions and creates no duplicates'
);

SELECT set_eq(
    'TABLE public.business_unit_user_roles', 'TABLE assignments_before_replay',
    'Replaying the role migration preserves existing grants'
);

SELECT * FROM finish();
ROLLBACK;
