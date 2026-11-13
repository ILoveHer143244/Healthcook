import 'recipe.dart';

/// Response of POST /api/recipes/match.
/// recommended = safe recipes, ordered by the ML similarity model (or by match % if the model is down)
/// flagged     = recipes with an allergy, preference or condition warning; shown separately, never promoted
class MatchResult {
  final List<Recipe> recommended;
  final List<Recipe> flagged;

  const MatchResult({required this.recommended, required this.flagged});
}
