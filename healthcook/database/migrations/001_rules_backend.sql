-- Run ONCE on a database that was created with the OLD schema.sql (before the rule-based backend).
-- A new database made from the current schema.sql already has these changes; do not run this on it.
-- MySQL Workbench: File > Open SQL Script > this file > lightning button.
USE healthcook;

-- All 11 diet options the apps offer (Vegetarian, Vegan, Lacto/Ovo Vegetarian, Pescatarian, Gluten/Dairy Free,
-- Halal, Low Carb, Low Fat, Low Sodium). "None" is simply no row.
ALTER TABLE user_preferences
  MODIFY preference ENUM('vegetarian','vegan','lacto_vegetarian','ovo_vegetarian','pescatarian','gluten_free','dairy_free',
                         'halal','low_carb','low_fat','low_sodium') NOT NULL;

-- Order of the ingredients in a recipe.
ALTER TABLE recipe_ingredients ADD COLUMN position SMALLINT NULL AFTER note;

-- The apps show fiber per serving.
ALTER TABLE recipe_nutrition ADD COLUMN fiber_g DECIMAL(8,2) NULL AFTER sugar_g;

-- One meal plan per user per week.
ALTER TABLE meal_plans ADD UNIQUE KEY one_plan_per_week (user_id, week_start);
