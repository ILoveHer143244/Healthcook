/// One ingredient found in a photo (from the backend /scan/detect response).
class Detection {
  final int? ingredientId;
  final String name;
  final double confidence;

  const Detection({this.ingredientId, required this.name, required this.confidence});

  /// Show a "not sure" marker below this confidence.
  bool get notSure => confidence < 0.5;
}
