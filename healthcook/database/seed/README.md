Seed files. Load them with:  cd backend && npm run seed   (safe to run again; existing recipes are skipped)
Check them without a database:  cd backend && npm test   (tests/seed.test.js)

Included now:
- ingredients.csv         all 124 YOLO classes + the extra ingredients the sample recipes use;
                          animal_source and allergens are tagged (CHECK the allergen tags with the dietitian)
- recipes.json            9 SAMPLE recipes (the mobile app's dummy data) - replace with the real dataset
- condition_rules.csv     DRAFT limits (% daily value per serving) - the dietitian must confirm them
- allergens.csv, conditions.csv

Put seed files here:
- recipes.json            (the 92-recipe dataset)
- ingredients.csv         (all ingredients: nutrition per 100 g, allergen group, input_mode)
- ingredient_classes.csv  (generated from dataset/: YOLO class -> ingredient, detect vs checklist)
- allergens.csv           (starter list is included)
- conditions.csv          (start with the 3-4 conditions you can support with dietitian-approved rules;
                           add kidney disease, gout, fatty liver, obesity ONLY when their rules are approved)
- condition_rules.csv     (condition -> nutrient limit; written WITH the dietitian)
- wellness_content.json   (organs, conditions, foods; written in your own words, reviewed by the dietitian)

The FIRST super_admin is created with:
    cd backend && npm run seed:super-admin -- <email> <temporary-password> "Full Name"
There is no public staff sign-up.
