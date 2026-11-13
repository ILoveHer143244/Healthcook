# Evaluation plan (for Chapter 2 now, results in Chapter 3 later)

| What | How | Who |
| --- | --- | --- |
| YOLOv8 detection | Precision, recall, mAP@0.5, mAP@0.5:0.95 on a test set split by photo session (70/20/10); plus real kitchen photos | Team |
| Recommendation ranking | Precision@5 for ~10 test ingredient sets: baseline (match %) vs ML. Dietitian marks each result relevant 0/1 (ml-service/recommender/ratings_template.csv, evaluate.py) | Dietitian |
| Safety rules | Unit tests: no allergen / preference / condition conflict ever appears in `recommended` | Team (backend/tests) |
| Recipe clusters (optional) | Silhouette score, and the dietitian reviews and names the groups | Team + dietitian |
| Wellness suggestions | Percentage of suggested dishes the dietitian approves per organ/condition | Dietitian |
| Nutrition values | Dietitian reviews a random sample of recipes (computed values are estimates) | Dietitian |
| Software quality | ISO/IEC 25010 survey (experts, healthcare professionals, end users), weighted mean | Respondents |

State the limits: 92 recipes, no user history, lightweight classical ML. Do not claim the model learns from users yet.
