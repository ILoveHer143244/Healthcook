-- HealthCook draft schema (MySQL). Adjust after your ERD is final.
CREATE DATABASE IF NOT EXISTS healthcook CHARACTER SET utf8mb4;
USE healthcook;

-- ===== Users, roles, consent =====
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('user','admin','super_admin','reviewer') NOT NULL DEFAULT 'user',
  status ENUM('active','inactive','banned') NOT NULL DEFAULT 'active',
  must_change_password TINYINT(1) NOT NULL DEFAULT 0,
  birth_year SMALLINT NULL,
  sex VARCHAR(20) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_login_at TIMESTAMP NULL
);

CREATE TABLE consents (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  purpose VARCHAR(80) NOT NULL,          -- e.g. 'health_data'
  granted TINYINT(1) NOT NULL,
  granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Profile photo (Profile > Change photo). The app makes it small (512 px) before sending, so it fits here.
-- version goes up on every new photo, so the apps know when to load it again.
CREATE TABLE user_photos (
  user_id INT PRIMARY KEY,
  content_type VARCHAR(40) NOT NULL,     -- image/jpeg | image/png | image/webp
  data MEDIUMBLOB NOT NULL,
  version INT NOT NULL DEFAULT 1,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===== Health profile =====
CREATE TABLE conditions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE        -- Diabetes, Hypertension, ...
);
CREATE TABLE user_conditions (
  user_id INT NOT NULL, condition_id INT NOT NULL,
  PRIMARY KEY (user_id, condition_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (condition_id) REFERENCES conditions(id)
);
-- Rules the dietitian approves: which nutrient limit applies to which condition
CREATE TABLE condition_rules (
  id INT AUTO_INCREMENT PRIMARY KEY,
  condition_id INT NOT NULL,
  nutrient ENUM('calories','sodium','sugar','saturated_fat','potassium','phosphorus','protein') NOT NULL,
  max_percent_dv DECIMAL(5,2) NULL,       -- flag if a serving exceeds this % of daily value
  approved_by INT NULL,                   -- reviewer user id
  FOREIGN KEY (condition_id) REFERENCES conditions(id)
);
CREATE TABLE allergens (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL UNIQUE        -- crustacean, fish, egg, milk, peanut, ...
);
CREATE TABLE user_allergens (
  user_id INT NOT NULL, allergen_id INT NOT NULL,
  PRIMARY KEY (user_id, allergen_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (allergen_id) REFERENCES allergens(id)
);
CREATE TABLE user_preferences (
  user_id INT NOT NULL,
  preference ENUM('vegetarian','vegan','lacto_vegetarian','ovo_vegetarian','pescatarian','gluten_free','dairy_free',
                  'halal','low_carb','low_fat','low_sodium') NOT NULL,   -- the 11 diet options in the apps (rules: dietaryPreferences.service.js)
  PRIMARY KEY (user_id, preference),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===== Ingredients =====
CREATE TABLE ingredients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  local_name VARCHAR(100) NULL,
  category VARCHAR(60) NOT NULL,
  input_mode ENUM('detect','checklist') NOT NULL DEFAULT 'checklist',
  animal_source ENUM('none','meat','seafood','egg','dairy') NOT NULL DEFAULT 'none',  -- used by vegetarian/vegan rules
  yolo_class VARCHAR(80) NULL,            -- matches ml-service/training/classes.txt
  image_url VARCHAR(255) NULL,
  -- nutrition per 100 g (PhilFCT / USDA)
  calories DECIMAL(8,2), protein_g DECIMAL(8,2), carbs_g DECIMAL(8,2), fat_g DECIMAL(8,2),
  saturated_fat_g DECIMAL(8,2), sodium_mg DECIMAL(8,2), sugar_g DECIMAL(8,2),
  potassium_mg DECIMAL(8,2), phosphorus_mg DECIMAL(8,2),
  fiber_g DECIMAL(8,2), cholesterol_mg DECIMAL(8,2),
  nutrition_note VARCHAR(120) NULL,       -- e.g. "approximate - verify against PhilFCT/USDA"
  description TEXT NULL                   -- Ingredient Information page (seed: ingredient_nutrition_per_100g.csv)
);
CREATE TABLE ingredient_allergens (
  ingredient_id INT NOT NULL, allergen_id INT NOT NULL,
  PRIMARY KEY (ingredient_id, allergen_id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
  FOREIGN KEY (allergen_id) REFERENCES allergens(id)
);

-- ===== Recipes =====
CREATE TABLE recipes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  category VARCHAR(60),                   -- ulam, sabaw, pancit, kakanin, dessert, snack
  difficulty ENUM('easy','medium','hard') NOT NULL,
  prep_minutes INT, cook_minutes INT, servings INT,
  image_url VARCHAR(255),
  source_url VARCHAR(255),
  validation_status ENUM('draft','pending','approved') NOT NULL DEFAULT 'draft',
  validated_by INT NULL, validated_at TIMESTAMP NULL,
  FOREIGN KEY (validated_by) REFERENCES users(id)
);
CREATE TABLE recipe_ingredients (
  recipe_id INT NOT NULL, ingredient_id INT NOT NULL,
  amount DECIMAL(10,2), unit VARCHAR(30), note VARCHAR(120),
  position SMALLINT NULL,                  -- order shown in the recipe's ingredient list
  PRIMARY KEY (recipe_id, ingredient_id),
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
);
CREATE TABLE recipe_steps (
  recipe_id INT NOT NULL, step_no INT NOT NULL, instruction TEXT NOT NULL,
  PRIMARY KEY (recipe_id, step_no),
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
);
CREATE TABLE recipe_nutrition (            -- per serving
  recipe_id INT PRIMARY KEY,
  calories DECIMAL(8,2), protein_g DECIMAL(8,2), carbs_g DECIMAL(8,2), fat_g DECIMAL(8,2),
  saturated_fat_g DECIMAL(8,2), sodium_mg DECIMAL(8,2), sugar_g DECIMAL(8,2), fiber_g DECIMAL(8,2),
  is_estimated TINYINT(1) DEFAULT 0,      -- 1 if computed from ingredients
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
);
CREATE TABLE recipe_labels (                -- Heart-Friendly, Low-Sodium, Low-Sugar...
  recipe_id INT NOT NULL, label VARCHAR(40) NOT NULL,
  PRIMARY KEY (recipe_id, label),
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
);

-- ===== Meal planner =====
CREATE TABLE meal_plans (
  id INT AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL, week_start DATE NOT NULL,   -- week_start = Monday
  UNIQUE KEY one_plan_per_week (user_id, week_start),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE TABLE meal_plan_items (
  id INT AUTO_INCREMENT PRIMARY KEY, plan_id INT NOT NULL, recipe_id INT NOT NULL,
  day_of_week TINYINT NOT NULL, meal_type ENUM('breakfast','lunch','dinner','snack') NOT NULL,
  is_eaten TINYINT(1) NOT NULL DEFAULT 0,   -- optional Mark as eaten (keep it tiny, not a full tracker)
  FOREIGN KEY (plan_id) REFERENCES meal_plans(id) ON DELETE CASCADE,
  FOREIGN KEY (recipe_id) REFERENCES recipes(id)
);

-- ===== Dietitian review (approve or return with comments) =====
CREATE TABLE recipe_reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  recipe_id INT NOT NULL, reviewer_id INT NOT NULL,
  decision ENUM('approved','returned') NOT NULL,
  comment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
  FOREIGN KEY (reviewer_id) REFERENCES users(id)
);

-- ===== Shopping list (items added from a plan or from missing ingredients in scan results) =====
CREATE TABLE shopping_list_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL, ingredient_id INT NOT NULL,
  amount DECIMAL(10,2), unit VARCHAR(30),
  checked TINYINT(1) NOT NULL DEFAULT 0,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
);

-- ===== Wellness Guide =====
CREATE TABLE wellness_organs (
  id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(40) NOT NULL UNIQUE,
  function_text TEXT, healthy_practices TEXT, validated TINYINT(1) DEFAULT 0
);
CREATE TABLE wellness_organ_conditions (
  organ_id INT NOT NULL, condition_id INT NOT NULL, PRIMARY KEY (organ_id, condition_id),
  FOREIGN KEY (organ_id) REFERENCES wellness_organs(id), FOREIGN KEY (condition_id) REFERENCES conditions(id)
);
CREATE TABLE wellness_organ_labels (        -- which recipe labels support which organ
  organ_id INT NOT NULL, label VARCHAR(40) NOT NULL, PRIMARY KEY (organ_id, label),
  FOREIGN KEY (organ_id) REFERENCES wellness_organs(id)
);

-- ===== Save for later (from scan results or recipe detail) =====
CREATE TABLE saved_recipes (
  user_id INT NOT NULL, recipe_id INT NOT NULL, saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, recipe_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
);

-- ===== Rule-based Wellness links (dietitian reviews these tables) =====
CREATE TABLE wellness_condition_labels (     -- which recipe labels support which condition
  condition_id INT NOT NULL, label VARCHAR(40) NOT NULL, PRIMARY KEY (condition_id, label),
  FOREIGN KEY (condition_id) REFERENCES conditions(id)
);
CREATE TABLE ingredient_wellness_tags (      -- ingredient -> organ it is linked to (reviewed by the dietitian)
  ingredient_id INT NOT NULL, organ_id INT NOT NULL, PRIMARY KEY (ingredient_id, organ_id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
  FOREIGN KEY (organ_id) REFERENCES wellness_organs(id)
);

-- ===== Machine learning support (the dietitian approves what the model is compared against) =====
CREATE TABLE organ_target_profiles (          -- target nutrient profile per organ or condition (ML #3 compares recipes to it)
  id INT AUTO_INCREMENT PRIMARY KEY,
  organ_id INT NULL, condition_id INT NULL,
  nutrient ENUM('calories','protein_g','carbs_g','fat_g','saturated_fat_g','sodium_mg','sugar_g') NOT NULL,
  target_value DECIMAL(10,2) NOT NULL,
  approved_by INT NULL,                       -- reviewer user id, NULL means NOT approved yet
  FOREIGN KEY (organ_id) REFERENCES wellness_organs(id),
  FOREIGN KEY (condition_id) REFERENCES conditions(id),
  FOREIGN KEY (approved_by) REFERENCES users(id)
);
CREATE TABLE recipe_clusters (                -- optional offline k-means groups, the dietitian names them
  recipe_id INT NOT NULL, cluster_id INT NOT NULL,
  cluster_name VARCHAR(80) NULL,              -- set by the dietitian
  model_version VARCHAR(40) NOT NULL,
  PRIMARY KEY (recipe_id, model_version),
  FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
);

-- ===== Admin: logs and analytics =====
CREATE TABLE system_logs (
  id BIGINT AUTO_INCREMENT PRIMARY KEY, level ENUM('info','success','warning','error') NOT NULL,
  source VARCHAR(40), event VARCHAR(200), user_id INT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE usage_events (                 -- scans, searches, plan creation (no health data)
  id BIGINT AUTO_INCREMENT PRIMARY KEY, event_type VARCHAR(40) NOT NULL,
  user_id INT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
