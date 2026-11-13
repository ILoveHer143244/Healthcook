# Scan-to-recommendation flow (Figure 5 in the paper)

Rule of the design:  RULES decide what is safe.  MACHINE LEARNING decides the order.

Part 1 - photo to detected list  (ML #1: YOLOv8)
0. App: user takes/chooses a photo; app resizes it. Sends the photo only, no health info.
1. App -> API:   POST /api/scan/detect  (multipart "image" + Bearer token)
2. API -> ML:    POST /detect           (timeout ~15 s). Only the API can reach Flask.
3. ML -> API:    { "detections": [ { "ingredient": "onion", "confidence": 0.91 } ] }
4. API -> App:   [ { id, name, localName, confidence, notSure } ]  (maps YOLO class -> ingredients row; logs a 'scan' event, no image)
   The USER confirms: removes wrong chips, adds missed ones, ticks the pantry checklist (GET /api/ingredients).

Part 2 - confirmed list to recipes
5. App -> API:   POST /api/recipes/match  { "ingredientIds": [3, 7, 12] }   (user comes from the token)
6. API <-> MySQL: recipes + ingredients, the user's conditions / allergies / preferences, labels.
7. RULES (services/rules): match % -> allergy check -> preference check -> condition flags
        safe recipes     -> go on to step 8
        unsafe recipes   -> `flagged` with warnings; NEVER sent to the model
8. ML #2 (ml-service /rank): ranks ONLY the safe recipes by similarity (TF-IDF + cosine).
        If the model is down, the rule order (match %) is used.
9. API -> App:   { recommended: [...], flagged: [...], mlUsed }
   Tap a card: GET /api/recipes/:id.  Tap an ingredient: GET /api/ingredients/:id.
   "Add missing ingredients": POST /api/shopping-list/items { recipeId, missingOnly: true }.
10. App -> API:  POST /api/saved-recipes { recipeId }   or   POST /api/meal-plans/items { recipeId, dayOfWeek, mealType }

Wellness Guide food suggestions (ML #3, ml-service /suggest-foods)
- The dietitian approves a target nutrient profile per organ or condition (table organ_target_profiles).
- The backend sends only recipes that are safe for that user; the model ranks them by closeness to the target.

Errors: ML down -> detect returns 503 -> "Scanner unavailable, add ingredients manually"; /rank down -> rule order;
nothing detected -> empty state; low confidence -> "not sure" marker; bad photo -> 400; expired token -> login;
no matches -> empty state.

Note: "flag" means shown in a separate "may not suit you" group with warnings. It is not hidden and never promoted.
