/**
* OPAL Program
*
* MODULE      : add_permission_generate_standard_letter.sql
*
* DESCRIPTION : Add the generate_standard_letter permission.
*
* VERSION HISTORY:
*
* Date          Author         Version     Nature of Change
* ----------    -----------    --------    ----------------------------------------------------------------------------
* 21/12/2026    TT             1.0         PO-12959 - DB - User - Create new permission – Generate Standard Letter
*
**/

ALTER TYPE t_permissions_enum
    ADD VALUE IF NOT EXISTS 'GENERATE_STANDARD_LETTER';
