import 'recipe.dart';

/// Response of POST /api/recipes/match.
/// recommended = safe recipes, ordered by the ML similarity model (or by match % if the model is down)
/// flagged     = recipes with an allergy, preference or condition warning; shown separately, never promoted
/// unknownIngredients = scanned names the database does not know (they did not count in the match)
class MatchResult {
  final List<Recipe> recommended;
  final List<Recipe> flagged;
  final List<String> unknownIngredients;

  const MatchResult({required this.recommended, required this.flagged, this.unknownIngredients = const []});
}
