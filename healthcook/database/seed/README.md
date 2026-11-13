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
