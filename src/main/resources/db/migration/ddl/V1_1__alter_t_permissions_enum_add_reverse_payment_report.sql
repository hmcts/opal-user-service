
/**
* OPAL Program
*
* MODULE      : alter_t_permissions_enum_add_reverse_payment_report.sql
*
* DESCRIPTION : Extends the existing t_permissions_enum in the
*               OPAL User database to include the
*               REVERSE_PAYMENT_REPORT permission.
*
*               Complements the database changes introduced
*               under PO-11469 for the Reversed Payments Report.
*
* PARAMETERS  : None
*
* VERSION HISTORY:
*
* Date         Author      Version   Nature of Change
* -----------  ----------  --------  ----------------------------------------
* 08/12/2026   I Chandio   1.0       PO-12529 - Add REVERSE_PAYMENT_REPORT permission
*                                    to the existing t_permissions_enum.
*
**/

ALTER TYPE public.t_permissions_enum
    ADD VALUE IF NOT EXISTS 'REVERSE_PAYMENT_REPORT';

COMMENT ON TYPE public.t_permissions_enum IS
    'Defines the permissions available to users within the OPAL application, including report-specific permissions such as REVERSE_PAYMENT_REPORT.';
