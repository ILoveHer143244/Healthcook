import '../models/detection.dart';
import '../models/match_result.dart';
import 'dummy_data.dart';

/// DUMMY DATA so you can build the screens before the backend is ready.
/// The values come from services/dummy_data.dart. Replace the inside of these methods
/// with real calls to the Node.js API (see core/api_client.dart) later.
class RecipeService {
  /// Later: POST /api/scan/detect (photo) -> detections
  Future<List<Detection>> detect(String imagePath) async => DummyData.detections;

  /// Later: POST /api/recipes/match { ingredientIds } -> { recommended, flagged }
  Future<MatchResult> match(List<String> ingredients) async {
    final found = DummyData.recipesNamed(DummyData.scanResultNames);
    return MatchResult(
      recommended: found.where((r) => !r.isFlagged).toList(),
      flagged: found.where((r) => r.isFlagged).toList(),
    );
  }
}
