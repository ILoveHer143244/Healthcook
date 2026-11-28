# backend (Node.js + Express): rules, API, business logic

    cd backend
    copy .env.example .env            (Mac/Linux: cp .env.example .env) then fill in the values
    npm install
    npm run check:db                  (can the backend reach MySQL? shows the number of tables)
    npm run seed                      (loads database/seed/ into MySQL; safe to run again)
    npm test                          (no database needed: the API tests use a fake one)
    npm run dev                       (http://localhost:3000)

A database made with an OLDER schema.sql needs `database/migrations/001_rules_backend.sql` once before `npm run seed`.
Never commit .env.

## Where things are
| Folder | What |
| --- | --- |
| `src/services/rules/` | the rule-based logic (see below) |
| `src/services/recommendation.service.js` | scan pipeline: rules decide what is safe, ML decides the order |
| `src/services/ml/` | client for the Python ml-service |
| `src/controllers/` | what each endpoint does |
| `src/routes/` | the URLs (routes not built yet answer 501) |
| `src/data/` | the SQL (MySQL) |
| `scripts/` | `import_recipes.js` (npm run seed), `seed_super_admin.js`, `check_db.js` |
| `tests/` | `npm test`; `fakeRepos.js` is an in-memory database filled from the seed files |

## Rule-based matching: which endpoint uses which rule
Every endpoint below checks recipes against the signed-in user's conditions, allergies and diet preferences
with `rules/safety.service.js` (allergenCheck + dietaryPreferences + conditionFlags).

| Endpoint | App feature | Rules used |
| --- | --- | --- |
| `POST /api/recipes/match` | Food Scan > Get Recipes | ingredientNames (Ampalaya -> ampalaya (bitter gourd)), matching (match %, missing), safety -> `recommended` / `flagged` |
| `GET /api/recipes` | Recipe Library (green/red dot, filters) | safety, nutritionLabels (labels, highIn) |
| `GET /api/recipes/:id` | Recipe Detail ("May not suit your health conditions") | safety, nutritionLabels |
| `POST /api/meal-plans/generate` | Meal Planner > Auto-Generate Plan | mealPlanner (safe recipes only) |
| `POST /api/meal-plans/items` | Add to Meal Plan | safety (answer includes warnings) |
| `GET /api/meal-plans` | Weekly Meal Planner | safety (warnings per item) |
| `PUT /api/profile/health` | Onboarding + Profile tabs | vocabulary (app words -> database codes) |

Other endpoints that work: `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/profile`,
`POST /api/profile/consent`, `DELETE /api/meal-plans/items/:id`. Every endpoint except register/login needs
`Authorization: Bearer <token>`.

If `npm install` fails on bcrypt, install the Node.js "LTS" version and Windows build tools, or ask for the bcryptjs swap.
