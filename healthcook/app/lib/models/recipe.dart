/// A recipe in the match results (from the backend /recipes/match response).
class Recipe {
  final int id;
  final String name;
  final int matchPercent;
  final List<String> missing;
  final List<String> labels;
  final List<String> warnings; // allergy or "may not suit" messages
  final String difficulty;
  final int prepMinutes;
  final int calories;

  const Recipe({
    required this.id,
    required this.name,
    required this.matchPercent,
    required this.missing,
    required this.labels,
    required this.warnings,
    required this.difficulty,
    required this.prepMinutes,
    required this.calories,
  });
}
