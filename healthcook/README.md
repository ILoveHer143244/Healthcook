# HealthCook

Filipino recipe recommendation and wellness information system (mobile, web, admin).
Hybrid design: RULES decide what is safe, MACHINE LEARNING decides the order.
- Machine learning (ml-service/): YOLOv8 ingredient detection, similarity ranking of recipes, Wellness food suggestions.
- Rules (backend/src/services/rules/): allergy warnings, condition flags, labels, dietary preferences, match %.
- The Wellness Guide text is dietitian-validated content, not a model.
See docs/ml-vs-rules.md.

## Parts
| Folder | What it is | Tech |
| --- | --- | --- |
| `app/` | Mobile + web + admin UI | Flutter |
| `backend/` | REST API, rules, business logic | Node.js + Express |
| `ml-service/` | Machine learning: detection (YOLOv8), ranking and suggestions (scikit-learn) | Python + Flask |
| `database/` | Schema and seed data | MySQL |
| `dataset/` | Ingredient photos (NOT in Git) | CVAT, Colab |
| `docs/` | Papers, diagrams, Figma exports, scan flow, ML vs rules, evaluation plan, dietitian claims sheet | |

## Flow
Flutter app -> Node.js backend -> (MySQL | Cloudinary | Flask /detect). The app never calls Flask directly.
See `docs/scan-flow.md`.

## Run order (local)
1. MySQL: create database `healthcook`, then run `database/schema.sql`.
2. Backend: `cd backend`, copy `.env.example` to `.env` (fill it in), `npm install`, `npm run dev` (port 3000). Tests: `npm test`.
3. First staff account: `npm run seed:super-admin -- <email> <temporary-password> "Full Name"`.
4. ML service: `cd ml-service`, create a venv, `pip install -r requirements.txt`, `python app.py` (port 5000). Tests: `python -m unittest discover -s tests`.
5. App: see `app/README.md`.

## Roles
`user`, `admin`, `super_admin`, `reviewer` (dietitian). Only `super_admin` can create staff accounts.
Never commit `.env`.

## Status of this starter
Tested: backend unit tests (including the rules-then-ML pipeline), API start-up and role protection, the recommender and its Flask endpoints, file/route consistency.
NOT tested: Flutter code (not compiled), schema.sql on a real MySQL server, YOLOv8 detection (no trained model yet; /detect needs ultralytics and best.pt).
