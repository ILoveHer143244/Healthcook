"""ML #2: similarity ranking of recipes.

The backend sends ONLY recipes that already passed the safety rules (allergy, preference, condition).
This model can only reorder what it receives; it cannot add a recipe or bring back a flagged one.

Method: each recipe becomes a TF-IDF vector of its ingredients, and recipes are ranked by cosine
similarity to the user's confirmed ingredients. Rare ingredients count more than common ones
(garlic and onion appear everywhere), so this is different from the plain match % baseline.
"""
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


def _doc(ingredients):
    return " ".join(i.strip().lower().replace(" ", "_") for i in ingredients if i and i.strip())


def rank_recipes(user_ingredients, recipes, top_n=20):
    """recipes: [{"id": 1, "ingredients": ["onion", ...]}]. Returns [{"id", "score"}], best first."""
    if not recipes:
        return []
    docs = [_doc(r.get("ingredients", [])) for r in recipes]
    user_doc = _doc(user_ingredients)
    try:
        vectorizer = TfidfVectorizer(token_pattern=r"[^ ]+")  # one ingredient = one token
        matrix = vectorizer.fit_transform(docs + [user_doc])
        sims = cosine_similarity(matrix[-1], matrix[:-1]).ravel()
    except ValueError:  # nothing to compare (all empty)
        sims = np.zeros(len(recipes))
    order = np.argsort(-sims, kind="stable")
    return [{"id": recipes[i]["id"], "score": round(float(sims[i]), 4)} for i in order[:top_n]]
