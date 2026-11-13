"""Shared helpers. Nutrient names match the backend (per serving)."""
import numpy as np

NUTRIENTS = ["calories", "protein_g", "carbs_g", "fat_g", "saturated_fat_g", "sodium_mg", "sugar_g"]


def nutrition_matrix(recipes, keys=None):
    """Rows = recipes, columns = nutrients. Missing values count as 0."""
    keys = keys or NUTRIENTS
    return np.array([[float(r.get("nutrition", {}).get(k, 0) or 0) for k in keys] for r in recipes])
