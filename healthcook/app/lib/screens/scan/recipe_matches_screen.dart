import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/detection.dart';
import '../../models/match_result.dart';
import '../../services/dummy_data.dart';
import '../../services/healthcook_api.dart';
import '../../widgets/back_link.dart';
import '../../widgets/load_state.dart';
import '../../widgets/recipe_card.dart';
import 'detected_ingredients_screen.dart';

/// Figma "Get Recipes": the detected ingredients and the recommended recipes.
/// The backend matches them with the rules (POST /api/recipes/match): match %, then this user's
/// allergy / diet / condition checks. Recipes with a warning are shown in their own group below,
/// never mixed with the safe ones.
/// Open it with the detections as arguments (the sample scan is used when there are none).
class RecipeMatchesScreen extends StatefulWidget {
  const RecipeMatchesScreen({super.key});

  @override
  State<RecipeMatchesScreen> createState() => _RecipeMatchesScreenState();
}

class _RecipeMatchesScreenState extends State<RecipeMatchesScreen> {
  List<Detection>? _detections;
  late Future<MatchResult> _result;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_detections == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      _detections = args is List<Detection> ? args : DummyData.detections;
      _load();
    }
  }

  void _load() => _result = HealthCookApi.instance.match([for (final d in _detections!) d.name]);

  @override
  Widget build(BuildContext context) {
    void open(Object recipe) => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ingredients Detected',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kTextGrey)),
                  const SizedBox(height: 8),
                  DetectionChipGrid(detections: _detections!),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FutureBuilder<MatchResult>(
              future: _result,
              builder: (context, snap) {
                if (snap.hasError) return ErrorView(message: snap.error.toString(), onRetry: () => setState(_load));
                if (!snap.hasData) return const LoadingView();
                final result = snap.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Recommended Recipes', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    if (result.recommended.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text('No safe recipe uses these ingredients yet.', style: TextStyle(color: kTextGrey)),
                      ),
                    CardGrid(children: [
                      for (final r in result.recommended)
                        RecipeCard(recipe: r, showMatch: true, colorDifficulty: true, onTap: () => open(r)),
                    ]),
                    if (result.flagged.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('May not suit your health conditions',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kRed)),
                      const SizedBox(height: 10),
                      CardGrid(children: [
                        for (final r in result.flagged)
                          RecipeCard(recipe: r, showMatch: true, colorDifficulty: true, onTap: () => open(r)),
                      ]),
                    ],
                    if (result.unknownIngredients.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text('Not in our ingredient list yet: ${result.unknownIngredients.join(', ')}',
                            style: TextStyle(fontSize: 12, color: kTextGrey)),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            const ScanActions(),
          ],
        ),
      ),
    );
  }
}
