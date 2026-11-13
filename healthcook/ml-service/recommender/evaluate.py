"""Evaluation for the recommender (goes into Chapter 3 results).

ratings.csv columns: test_case_id, method (baseline | ml), rank, recipe_id, relevant
  - For ~10 test ingredient sets, list the top results from the plain match-% baseline and from the ML ranking.
  - The dietitian marks each result relevant = 1 (suitable and sensible) or 0.
Run:  python -m recommender.evaluate ratings.csv
"""
import sys
import pandas as pd


def precision_at_k(relevant_flags, k=5):
    top = list(relevant_flags)[:k]
    return sum(top) / k if k else 0.0


def mean_precision_at_k(df, k=5):
    """Mean precision@k per method. Returns {method: value}."""
    out = {}
    for method, g in df.groupby("method"):
        per_case = []
        for _, case in g.groupby("test_case_id"):
            case = case.sort_values("rank")
            per_case.append(precision_at_k(case["relevant"].tolist(), k))
        out[method] = sum(per_case) / len(per_case)
    return out


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else "ratings_template.csv"
    for method, value in mean_precision_at_k(pd.read_csv(path), 5).items():
        print(f"{method}: mean precision@5 = {value:.3f}")
