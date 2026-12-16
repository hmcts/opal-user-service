/**
* CGI OPAL Program
*
* MODULE      : V1_91__add_write_off_permission.sql
*
* DESCRIPTION : Add the Write Off permission to the User database enum.
*
* VERSION HISTORY:
*
* Date          Author           Version     Nature of Change
* ----------    -------------    --------    ----------------------------------------------------------------------------
* 16/12/2026    Declan Clarke  1.0         PO-12494 / PO-3456 Add WRITE_OFF to t_permissions_enum.
*
**/

ALTER TYPE public.t_permissions_enum
    ADD VALUE IF NOT EXISTS 'WRITE_OFF';
