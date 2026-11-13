import '../models/detection.dart';
import '../models/match_result.dart';
import '../models/recipe.dart';

/// DUMMY DATA so you can build the screens before the backend is ready.
/// The numbers below are SAMPLE values only. Replace the inside of these methods
/// with real calls to the Node.js API (see core/api_client.dart) later.
class RecipeService {
  /// Later: POST /api/scan/detect (photo) -> detections
  Future<List<Detection>> detect(String imagePath) async {
    return const [
      Detection(ingredientId: 1, name: 'onion', confidence: 0.91),
      Detection(ingredientId: 2, name: 'garlic', confidence: 0.88),
      Detection(ingredientId: 3, name: 'sitaw', confidence: 0.48),
    ];
  }

  /// Later: POST /api/recipes/match { ingredientIds } -> { recommended, flagged }
  Future<MatchResult> match(List<String> ingredients) async {
    return const MatchResult(
      recommended: [
        Recipe(
          id: 1,
          name: 'Ginisang Sitaw',
          matchPercent: 100,
          missing: [],
          labels: ['Low-Sugar'],
          warnings: [],
          difficulty: 'easy',
          prepMinutes: 15,
          calories: 150,
        ),
      ],
      flagged: [
        Recipe(
          id: 2,
          name: 'Tinola',
          matchPercent: 60,
          missing: ['sayote', 'malunggay leaves'],
          labels: ['Low-Sodium'],
          warnings: ['Sample warning: may not suit your condition'],
          difficulty: 'medium',
          prepMinutes: 40,
          calories: 220,
        ),
      ],
    );
  }
}
