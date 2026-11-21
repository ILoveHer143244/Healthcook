import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../services/dummy_data.dart';
import '../../widgets/back_link.dart';
import '../../widgets/recipe_card.dart';
import 'detected_ingredients_screen.dart';

/// Figma "Get Recipes": the detected ingredients and the recommended recipes.
/// Recipes with a warning are shown in their own group below, never mixed with the safe ones.
class RecipeMatchesScreen extends StatelessWidget {
  const RecipeMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Later: the response of POST /api/recipes/match.
    final results = DummyData.recipesNamed(DummyData.scanResultNames);
    final recommended = results.where((r) => !r.isFlagged).toList();
    final flagged = results.where((r) => r.isFlagged).toList();
    void open(Object recipe) => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackLink()),
            const ScanTitle('Ingredient Recipes'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kTextGrey),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ingredients Detected', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  DetectionChipGrid(detections: DummyData.detections),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Recommended Recipes', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            for (final r in recommended) ...[
              RecipeCard(recipe: r, showMatch: true, onTap: () => open(r)),
              const SizedBox(height: 16),
            ],
            if (flagged.isNotEmpty) ...[
              const SizedBox(height: 4),
              const Text('May not suit your health conditions',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kRed)),
              const SizedBox(height: 10),
              for (final r in flagged) ...[
                RecipeCard(recipe: r, showMatch: true, onTap: () => open(r)),
                const SizedBox(height: 16),
              ],
            ],
            const SizedBox(height: 8),
            const ScanActions(),
          ],
        ),
      ),
    );
  }
}
