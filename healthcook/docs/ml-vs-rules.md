# Machine learning vs rule-based

Ask two questions about any feature:  (1) Does it learn from data?  (2) Can the dietitian read its exact logic?

## Machine learning (ml-service/)
| Feature | Model | Where |
| --- | --- | --- |
| Ingredient detection from a photo | YOLOv8 | ml-service/detection, POST /detect |
| Recipe ranking | Similarity (TF-IDF + cosine) | ml-service/recommender/ranker.py, POST /rank |
| Wellness food suggestions | Similarity to a dietitian-approved target profile | recommender/suggest.py, POST /suggest-foods |
| Recipe grouping (optional) | k-means clustering | recommender/clustering.py (offline) |

## Rule-based (backend/src/services/rules/)
| Feature | File |
| --- | --- |
| Ingredient names (Ampalaya / bitter gourd / Eggs -> database name) | ingredientNames.service.js |
| Match % (also the fallback order) | matching.service.js |
| Allergy warnings | allergenCheck.service.js |
| Condition flags ("may not suit"), limits from the condition_rules table | conditionFlags.service.js |
| Labels and filters (Codex thresholds), "High in ..." | nutritionLabels.service.js |
| Dietary preferences (all 11 app options) | dietaryPreferences.service.js |
| All personal warnings for one recipe (allergy + diet + condition) | safety.service.js |
| App words <-> database codes (Shellfish -> crustacean, mollusc) | vocabulary.service.js |
| Wellness links (recipe/ingredient to organ) | wellnessLinks.service.js |
| Meal plan generation (safe recipes only) | mealPlanner.service.js |
| Shopping list merge | shoppingList.service.js |

Which endpoint (and app screen) uses which rule: see backend/README.md.

## Neither
Accounts, roles, saved recipes, admin, logs, analytics (ordinary app code) and the Wellness Guide text
(written by the team, validated by the dietitian).

## The guarantee (tested)
backend/tests/recommendation.test.js proves: flagged recipes are never sent to the model, the model cannot bring one
back or invent an id, and if the model fails the rule order is used.

One sentence for the defense: "Rules decide what is safe, and machine learning decides what is most relevant."
