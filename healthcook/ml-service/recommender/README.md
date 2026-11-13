# Recommender (machine learning #2 and #3)

| File | What it does |
| --- | --- |
| ranker.py | Similarity ranking of recipes (TF-IDF + cosine). Used by POST /rank |
| suggest.py | Wellness suggestions: closeness to a dietitian-approved target profile. Used by POST /suggest-foods |
| clustering.py | Optional offline grouping of recipes by nutrients (k-means). The dietitian names the groups |
| evaluate.py | Precision@5 for baseline (match %) vs ML, from the dietitian's ratings |

Rules vs ML: the backend removes unsafe recipes FIRST (allergy, preference, condition) and sends only the safe
ones here. These functions only reorder what they receive.

Honest limits to state in the paper: 92 recipes, no user history, so this is lightweight classical ML.
Learning from users' saves is future work.
