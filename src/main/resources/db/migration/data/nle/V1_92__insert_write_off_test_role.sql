/**
* CGI OPAL Program
*
* MODULE      : V1_92__insert_write_off_test_role.sql
*
* DESCRIPTION : Seed the non-live Fines Write Off role after the enum migration.
*
* VERSION HISTORY:
*
* Date          Author           Version     Nature of Change
* ----------    -------------    --------    ----------------------------------------------------------------------------
* 16/12/2026    Declan Clarke  1.0         PO-12494 / PO-3456 Seed the Fines TEST ONLY - Write Off role.
*
**/

INSERT INTO public.roles (
    role_id,
    version_number,
    opal_domain_id,
    role_name,
    application_function_list
)
SELECT
    nextval('public.role_id_seq'),
    1,
    d.opal_domain_id,
    'TEST ONLY - Write Off',
    ARRAY['WRITE_OFF']::public.t_permissions_enum[]
FROM public.domain d
WHERE d.opal_domain_name = 'Fines'
  AND NOT EXISTS (
      SELECT 1
      FROM public.v_current_roles r
      WHERE r.opal_domain_id = d.opal_domain_id
        AND r.role_name = 'TEST ONLY - Write Off'
  );
