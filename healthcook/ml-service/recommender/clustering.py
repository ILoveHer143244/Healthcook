"""ML #3 (optional): group recipes by nutrient profile. The dietitian reviews and names the groups
(stored in recipe_clusters). Run it offline, not per request."""
import numpy as np
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score
from sklearn.preprocessing import StandardScaler
from .features import nutrition_matrix


def cluster_recipes(recipes, k=4, seed=42):
    """Returns {"assignments": {recipe_id: cluster}, "silhouette": float or None}."""
    if not recipes:
        return {"assignments": {}, "silhouette": None}
    k = max(1, min(k, len(recipes)))
    X = StandardScaler().fit_transform(nutrition_matrix(recipes))
    labels = KMeans(n_clusters=k, n_init="auto", random_state=seed).fit_predict(X)
    sil = float(silhouette_score(X, labels)) if 2 <= k <= len(recipes) - 1 else None
    return {"assignments": {r["id"]: int(c) for r, c in zip(recipes, labels)}, "silhouette": sil}
