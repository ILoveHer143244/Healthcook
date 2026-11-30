-- Run ONCE on a database that was created before ingredient descriptions were added (2026-11-30).
-- A new database made from the current schema.sql already has these columns; do not run this on it.
-- MySQL Workbench: File > Open SQL Script > this file > lightning button. Then run `npm run seed` again.
USE healthcook;

-- Ingredient Information page: a short description, and fiber / cholesterol per 100 g.
ALTER TABLE ingredients
  ADD COLUMN fiber_g DECIMAL(8,2) NULL AFTER phosphorus_mg,
  ADD COLUMN cholesterol_mg DECIMAL(8,2) NULL AFTER fiber_g,
  ADD COLUMN nutrition_note VARCHAR(120) NULL AFTER cholesterol_mg,
  ADD COLUMN description TEXT NULL AFTER nutrition_note;
