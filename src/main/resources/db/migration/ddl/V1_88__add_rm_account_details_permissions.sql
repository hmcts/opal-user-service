/**
* CGI OPAL Program
*
* MODULE      : add_rm_account_details_permissions.sql
*
* DESCRIPTION : Extend the User permission catalogue for RM Account Details.
*
* VERSION HISTORY:
*
* Date          Author         Version     Nature of Change
* ----------    -----------    --------    ----------------------------------------------------------------------------
* 10/12/2026    Chris Larkin   1.0         PO-11805 Add the four RM Account Details permissions.
*
**/

ALTER TYPE public.t_permissions_enum
    ADD VALUE IF NOT EXISTS 'RM_SEARCH_AND_VIEW_ACCOUNTS';

ALTER TYPE public.t_permissions_enum
    ADD VALUE IF NOT EXISTS 'RM_ACCOUNT_MAINTENANCE';

ALTER TYPE public.t_permissions_enum
    ADD VALUE IF NOT EXISTS 'RM_ADD_ACCOUNT_NOTES';

ALTER TYPE public.t_permissions_enum
    ADD VALUE IF NOT EXISTS 'RM_VIEW_CREDITOR_BANK_DETAILS';
