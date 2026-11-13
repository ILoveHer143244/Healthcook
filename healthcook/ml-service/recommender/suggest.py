"""ML #3: Wellness food suggestions.

A dietitian-approved TARGET PROFILE (for example for the heart: low sodium, low saturated fat) is compared
with each recipe's nutrition. Recipes closest to the target rank first. The targets are data written and
approved by the dietitian (table organ_target_profiles); the model only measures closeness.
"""
import numpy as np
from .features import NUTRIENTS, nutrition_matrix


def suggest_foods(target_profile, recipes, top_n=10):
    """target_profile: {"sodium_mg": 300, "saturated_fat_g": 2}. Returns [{"id", "score"}] (score 0-1)."""
    keys = [k for k in target_profile if k in NUTRIENTS]
    if not keys or not recipes:
        return []
    X = nutrition_matrix(recipes, keys)
    target = np.array([float(target_profile[k]) for k in keys])
    scale = X.std(axis=0)
    scale[scale == 0] = 1.0
    dist = np.linalg.norm((X - target) / scale, axis=1)
    score = 1.0 / (1.0 + dist)
    order = np.argsort(-score, kind="stable")
    return [{"id": recipes[i]["id"], "score": round(float(score[i]), 4)} for i in order[:top_n]]
