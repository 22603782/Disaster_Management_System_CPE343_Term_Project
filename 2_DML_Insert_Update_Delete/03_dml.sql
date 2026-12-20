-- CMPE343 - Disaster Management System
-- Task 2: INSERT, UPDATE, DELETE and optional integrity tests
-- The operations were already executed in Supabase on 2026-12-19.
-- Repository documentation: DO NOT rerun on the shared modified database.
-- For an authorized baseline reset only, coordinate with the team and run
-- 01 then 02 before running the following statements one at a time.
-- Capture the result of each SELECT before and after the relevant change.

-- 1. INSERT: before, action, after.
SELECT * FROM public.donation WHERE donation_id = 239;

INSERT INTO public.donation
    (donation_id, donor_name, donor_type, amount,
     donation_date, disaster_id, payment_method)
VALUES (239, 'Project Demo NGO', 'NGO', 1500,
        '2025-08-20', 105, 'Bank Transfer');

SELECT * FROM public.donation WHERE donation_id = 239;

-- 2. UPDATE: before, action, after.
SELECT * FROM public.supply WHERE supply_id = 1;

UPDATE public.supply
SET stock_quantity = 39900
WHERE supply_id = 1 AND stock_quantity = 38900;

SELECT * FROM public.supply WHERE supply_id = 1;

-- 3. DELETE: before, action, after.
SELECT * FROM public.donation WHERE donation_id = 238;

DELETE FROM public.donation
WHERE donation_id = 238
  AND donor_name = 'Kerem Kaya' AND amount = 150;

SELECT * FROM public.donation WHERE donation_id = 238;

-- 4. Optional constraint tests (already executed; keep commented in main script).
-- Execute each test separately only if repeating on an authorized baseline.
-- If a transaction remains aborted, run ROLLBACK separately.
-- Primary key violation: SQLSTATE 23505.
-- BEGIN;
-- UPDATE public.donation SET donation_id = 237
-- WHERE donation_id = 239;
-- ROLLBACK;

-- Foreign key violation: SQLSTATE 23503.
-- BEGIN;
-- UPDATE public.donation SET disaster_id = 999999
-- WHERE donation_id = 239;
-- ROLLBACK;
