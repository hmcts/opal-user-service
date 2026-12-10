/**
 * OPAL Program
 *
 * MODULE      : V1_89__insert_roles_data.sql
 * DESCRIPTION : Seed the four RM Account Details roles in non-live databases.
 *
 * CHANGE HISTORY:
 * Date        Author        Ticket     Nature of Change
 * ----------  ------------  ---------  --------------------------------------
 * 10/12/2026  Chris Larkin  PO-11774   Insert Maintenance role definitions.
 */

INSERT INTO public.roles (
    role_id, version_number, opal_domain_id, role_name, application_function_list
)
SELECT nextval('public.role_id_seq'),
       1,
       (SELECT opal_domain_id FROM public.domain WHERE opal_domain_name = 'Maintenance'),
       seed.role_name,
       seed.permissions
FROM (VALUES
    ('TEST ONLY - RM Account Enquiry',
     ARRAY['RM_SEARCH_AND_VIEW_ACCOUNTS']::public.t_permissions_enum[]),
    ('TEST ONLY - RM Account Maintenance',
     ARRAY['RM_SEARCH_AND_VIEW_ACCOUNTS', 'RM_ACCOUNT_MAINTENANCE']::public.t_permissions_enum[]),
    ('TEST ONLY - RM Creditor Bank Details Viewer',
     ARRAY['RM_VIEW_CREDITOR_BANK_DETAILS']::public.t_permissions_enum[]),
    ('TEST ONLY - RM Account Note Creator',
     ARRAY['RM_ADD_ACCOUNT_NOTES']::public.t_permissions_enum[])
) AS seed(role_name, permissions);
