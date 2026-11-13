"""Run:  cd ml-service && python -m unittest discover -s tests -v"""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import pandas as pd  # noqa: E402

from recommender.clustering import cluster_recipes  # noqa: E402
from recommender.evaluate import mean_precision_at_k, precision_at_k  # noqa: E402
from recommender.ranker import rank_recipes  # noqa: E402
from recommender.suggest import suggest_foods  # noqa: E402

RECIPES = [
    {"id": 1, "ingredients": ["sitaw", "garlic", "onion", "tomato"], "nutrition": {"sodium_mg": 150, "saturated_fat_g": 1, "sugar_g": 2}},
    {"id": 2, "ingredients": ["chicken whole", "ginger", "onion", "sayote", "malunggay leaves"], "nutrition": {"sodium_mg": 600, "saturated_fat_g": 4, "sugar_g": 3}},
    {"id": 3, "ingredients": ["pork belly", "soy sauce", "vinegar", "garlic"], "nutrition": {"sodium_mg": 1500, "saturated_fat_g": 9, "sugar_g": 4}},
    {"id": 4, "ingredients": ["eggplant", "egg", "onion"], "nutrition": {"sodium_mg": 300, "saturated_fat_g": 3, "sugar_g": 2}},
]


class RankerTests(unittest.TestCase):
    def test_best_overlap_ranks_first(self):
        r = rank_recipes(["sitaw", "garlic", "onion", "tomato"], RECIPES)
        self.assertEqual(r[0]["id"], 1)

    def test_only_given_ids_come_back(self):
        r = rank_recipes(["onion"], RECIPES[:2])
        self.assertEqual({x["id"] for x in r}, {1, 2})

    def test_top_n_limits_results(self):
        self.assertEqual(len(rank_recipes(["onion"], RECIPES, top_n=2)), 2)

    def test_empty_inputs_do_not_crash(self):
        self.assertEqual(rank_recipes(["onion"], []), [])
        self.assertEqual(len(rank_recipes([], RECIPES)), 4)
        self.assertEqual(len(rank_recipes(["onion"], [{"id": 9, "ingredients": []}])), 1)

    def test_rare_ingredient_counts_more_than_common_ones(self):
        # onion is in 3 recipes, eggplant in 1: matching eggplant should beat matching onion alone
        r = rank_recipes(["eggplant"], RECIPES)
        self.assertEqual(r[0]["id"], 4)


class SuggestTests(unittest.TestCase):
    def test_lowest_sodium_first_for_a_low_sodium_target(self):
        r = suggest_foods({"sodium_mg": 100}, RECIPES)
        self.assertEqual(r[0]["id"], 1)
        self.assertEqual(r[-1]["id"], 3)

    def test_unknown_nutrients_or_no_recipes_return_nothing(self):
        self.assertEqual(suggest_foods({"magic": 1}, RECIPES), [])
        self.assertEqual(suggest_foods({"sodium_mg": 100}, []), [])

    def test_scores_are_between_0_and_1(self):
        for x in suggest_foods({"sodium_mg": 100, "saturated_fat_g": 1}, RECIPES):
            self.assertTrue(0 < x["score"] <= 1)


class ClusteringTests(unittest.TestCase):
    def test_every_recipe_gets_a_cluster(self):
        out = cluster_recipes(RECIPES, k=2)
        self.assertEqual(set(out["assignments"]), {1, 2, 3, 4})

    def test_k_larger_than_data_is_handled(self):
        out = cluster_recipes(RECIPES[:2], k=5)
        self.assertEqual(len(out["assignments"]), 2)


class EvaluateTests(unittest.TestCase):
    def test_precision_at_k(self):
        self.assertAlmostEqual(precision_at_k([1, 1, 0, 1, 0], 5), 0.6)

    def test_mean_precision_by_method(self):
        df = pd.DataFrame(
            [
                {"test_case_id": 1, "method": "ml", "rank": i + 1, "recipe_id": i, "relevant": 1} for i in range(5)
            ]
            + [
                {"test_case_id": 1, "method": "baseline", "rank": i + 1, "recipe_id": i, "relevant": 1 if i < 2 else 0} for i in range(5)
            ]
        )
        out = mean_precision_at_k(df, 5)
        self.assertAlmostEqual(out["ml"], 1.0)
        self.assertAlmostEqual(out["baseline"], 0.4)


class ApiTests(unittest.TestCase):
    def setUp(self):
        import app as app_module
        self.client = app_module.app.test_client()

    def test_health(self):
        self.assertEqual(self.client.get("/health").get_json()["status"], "ok")

    def test_rank_ok(self):
        res = self.client.post("/rank", json={"userIngredients": ["sitaw", "garlic"], "recipes": RECIPES})
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.get_json()["ranking"][0]["id"], 1)

    def test_rank_only_returns_ids_that_were_sent(self):
        sent = RECIPES[:2]
        res = self.client.post("/rank", json={"userIngredients": ["pork belly"], "recipes": sent})
        self.assertEqual({x["id"] for x in res.get_json()["ranking"]}, {1, 2})

    def test_rank_rejects_bad_body(self):
        self.assertEqual(self.client.post("/rank", json={"recipes": "nope"}).status_code, 400)
        self.assertEqual(self.client.post("/rank", data="not json").status_code, 400)

    def test_suggest_ok_and_bad(self):
        ok = self.client.post("/suggest-foods", json={"targetProfile": {"sodium_mg": 100}, "recipes": RECIPES})
        self.assertEqual(ok.get_json()["ranking"][0]["id"], 1)
        self.assertEqual(self.client.post("/suggest-foods", json={"recipes": RECIPES}).status_code, 400)

    def test_detect_without_a_model_says_so(self):
        res = self.client.post("/detect")
        self.assertIn(res.status_code, (400, 503))


if __name__ == "__main__":
    unittest.main()
