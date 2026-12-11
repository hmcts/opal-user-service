/**
 * OPAL Program
 * MODULE      : V1_90__insert_business_unit_user_roles_data.sql
 * DESCRIPTION : Assign four non-live Account Details roles across two existing BU44 memberships.
 * CHANGE HISTORY:
 * Date        Author        Ticket     Nature of Change
 * 10/12/2026  Chris Larkin  PO-12774   Insert missing BU44 assignments.
 */

-- Assign the four Account Details roles using the two existing BU44 memberships.
INSERT INTO public.business_unit_user_roles (
    business_unit_user_role_id, business_unit_user_id, role_id
)
SELECT nextval('public.business_unit_user_role_id_seq'),
       m.business_unit_user_id,
       r.role_id
FROM   (VALUES
           (500000000, 'opal-test',    'TEST ONLY - RM Account Maintenance'),
           (500000000, 'opal-test',    'TEST ONLY - RM Creditor Bank Details Viewer'),
           (500000000, 'opal-test',    'TEST ONLY - RM Account Note Creator'),
           (500000009, 'opal-test-10', 'TEST ONLY - RM Account Enquiry')
       ) AS t(user_id, token_name, role_name)
JOIN public.users u ON u.user_id = t.user_id
                    AND u.token_name = t.token_name
JOIN public.business_unit_users m ON m.user_id = u.user_id
                                  AND m.business_unit_id = 44
JOIN public.business_units b ON b.business_unit_id = m.business_unit_id
JOIN public.domain d ON d.opal_domain_id = b.opal_domain_id
                     AND d.opal_domain_name = 'Maintenance'
JOIN public.roles r ON r.opal_domain_id = d.opal_domain_id
                    AND r.role_name = t.role_name
                    AND r.version_number = 1
ON CONFLICT (business_unit_user_id, role_id) DO NOTHING;
