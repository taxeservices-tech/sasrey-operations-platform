BEGIN;

-- ============================================================
-- 1. DRIVER ACCOUNT MAPPING TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS public.driver_account_mappings (
  user_id TEXT PRIMARY KEY
    REFERENCES public.users(id)
    ON DELETE RESTRICT,

  driver_id TEXT NOT NULL UNIQUE,

  active BOOLEAN NOT NULL DEFAULT TRUE,

  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT driver_account_mappings_driver_id_not_blank
    CHECK (LENGTH(TRIM(driver_id)) > 0)
);


-- ============================================================
-- 2. ENFORCE DRIVER ROLE WHEN CREATING OR CHANGING A MAPPING
-- ============================================================

CREATE OR REPLACE FUNCTION
  public.enforce_driver_account_mapping_role()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  mapped_user_role TEXT;
BEGIN
  SELECT role
  INTO mapped_user_role
  FROM public.users
  WHERE id = NEW.user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION
      'Driver account mapping references a nonexistent user.';
  END IF;

  IF mapped_user_role IS DISTINCT FROM 'DRIVER' THEN
    RAISE EXCEPTION
      'Only users with the DRIVER role can have driver account mappings.';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS
  trg_enforce_driver_account_mapping_role
ON public.driver_account_mappings;

CREATE TRIGGER
  trg_enforce_driver_account_mapping_role
BEFORE INSERT OR UPDATE
ON public.driver_account_mappings
FOR EACH ROW
EXECUTE FUNCTION
  public.enforce_driver_account_mapping_role();


-- ============================================================
-- 3. PREVENT MAPPED DRIVER ACCOUNTS FROM CHANGING ROLE
-- ============================================================

CREATE OR REPLACE FUNCTION
  public.prevent_mapped_driver_role_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.role IS DISTINCT FROM OLD.role
     AND NEW.role IS DISTINCT FROM 'DRIVER'
     AND EXISTS (
       SELECT 1
       FROM public.driver_account_mappings
       WHERE user_id = OLD.id
     )
  THEN
    RAISE EXCEPTION
      'Remove the driver account mapping before changing this user role.';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS
  trg_prevent_mapped_driver_role_change
ON public.users;

CREATE TRIGGER
  trg_prevent_mapped_driver_role_change
BEFORE UPDATE OF role
ON public.users
FOR EACH ROW
EXECUTE FUNCTION
  public.prevent_mapped_driver_role_change();


-- ============================================================
-- 4. AUTOMATICALLY UPDATE updated_at
-- ============================================================

CREATE OR REPLACE FUNCTION
  public.set_driver_account_mapping_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS
  trg_driver_account_mapping_updated_at
ON public.driver_account_mappings;

CREATE TRIGGER
  trg_driver_account_mapping_updated_at
BEFORE UPDATE
ON public.driver_account_mappings
FOR EACH ROW
EXECUTE FUNCTION
  public.set_driver_account_mapping_updated_at();


COMMIT;

