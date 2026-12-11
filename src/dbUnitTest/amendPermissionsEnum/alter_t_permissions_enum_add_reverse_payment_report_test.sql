
/**
* OPAL Program
*
* MODULE      : alter_t_permissions_enum_add_reverse_payment_report_test.sql
*
* DESCRIPTION : Unit tests to validate the addition of the
*               REVERSE_PAYMENT_REPORT permission to the existing
*               t_permissions_enum in the OPAL User database.
*
* PARAMETERS  : None
*
* VERSION HISTORY:
*
* Date         Author      Version   Nature of Change
* -----------  ----------  --------  ----------------------------------------
* 08/12/2026   I Chandio   1.0       Initial version - Validate the addition
*                                    of REVERSE_PAYMENT_REPORT permission.
*
**/

\timing on

SET client_min_messages TO NOTICE;

-- ============================================================
-- TEST 01 - Verify the existing enum type
-- ============================================================

DO $$
BEGIN
    RAISE NOTICE '=== TEST 01 - Verify t_permissions_enum exists ===';

    IF EXISTS (
        SELECT 1
        FROM pg_type t
        JOIN pg_namespace n
            ON n.oid = t.typnamespace
        WHERE t.typname = 't_permissions_enum'
          AND n.nspname = 'public'
          AND t.typtype = 'e'
    ) THEN
        RAISE NOTICE 'TEST 01 PASSED: t_permissions_enum exists.';
    ELSE
        RAISE EXCEPTION 'TEST 01 FAILED: t_permissions_enum does not exist.';
    END IF;
END;
$$;

-- ============================================================
-- TEST 02 - Verify the new enum value
-- ============================================================

DO $$
BEGIN
    RAISE NOTICE '=== TEST 02 - Verify REVERSE_PAYMENT_REPORT exists ===';

    IF EXISTS (
        SELECT 1
        FROM pg_enum e
        JOIN pg_type t
            ON t.oid = e.enumtypid
        JOIN pg_namespace n
            ON n.oid = t.typnamespace
        WHERE t.typname = 't_permissions_enum'
          AND n.nspname = 'public'
          AND e.enumlabel = 'REVERSE_PAYMENT_REPORT'
    ) THEN
        RAISE NOTICE 'TEST 02 PASSED: REVERSE_PAYMENT_REPORT exists.';
    ELSE
        RAISE EXCEPTION 'TEST 02 FAILED: REVERSE_PAYMENT_REPORT does not exist.';
    END IF;
END;
$$;

-- ============================================================
-- TEST 03 - Verify the enum type comment
-- ============================================================

DO $$
DECLARE
    v_comment TEXT;
BEGIN
    RAISE NOTICE '=== TEST 03 - Verify enum type comment ===';

    SELECT obj_description(
        'public.t_permissions_enum'::regtype,
        'pg_type'
    )
    INTO v_comment;

    IF v_comment IS NOT DISTINCT FROM
        'Defines the permissions available to users within the OPAL application, including report-specific permissions such as REVERSE_PAYMENT_REPORT.'
    THEN
        RAISE NOTICE 'TEST 03 PASSED: Enum type comment is correct.';
    ELSE
        RAISE EXCEPTION 'TEST 03 FAILED: Enum type comment is incorrect or missing.';
    END IF;
END;
$$;

-- ============================================================
-- TEST 04 - Verify the enum amendment is idempotent
-- ============================================================

BEGIN;

DO $$
DECLARE
    v_count INTEGER;
BEGIN
    RAISE NOTICE '=== TEST 04 - Verify enum amendment is idempotent ===';

    ALTER TYPE public.t_permissions_enum
        ADD VALUE IF NOT EXISTS 'REVERSE_PAYMENT_REPORT';

    SELECT COUNT(*)
    INTO v_count
    FROM pg_enum e
    JOIN pg_type t
        ON t.oid = e.enumtypid
    JOIN pg_namespace n
        ON n.oid = t.typnamespace
    WHERE t.typname = 't_permissions_enum'
      AND n.nspname = 'public'
      AND e.enumlabel = 'REVERSE_PAYMENT_REPORT';

    IF v_count = 1 THEN
        RAISE NOTICE 'TEST 04 PASSED: Enum amendment is idempotent.';
    ELSE
        RAISE EXCEPTION 'TEST 04 FAILED: Unexpected enum value count.';
    END IF;
END;
$$;

ROLLBACK;

-- ============================================================
-- END OF UNIT TESTS
-- ============================================================
