import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/recipe.dart';
import 'app_image.dart';
import 'tag_chip.dart';

/// The big recipe card used on Home, Recipe Library and the scanner results.
///
/// [showMatch]: "95% match" badge on the photo (green, or red when the recipe is flagged).
/// [showNutrition]: Calories / Protein / Fiber row instead of "425 cal • Medium".
/// [showDot]: green or red dot in the bottom-right corner (Recipe Library).
/// [showTimeChip]: green "20 minutes" chip in the bottom-right corner (Home).
/// [colorDifficulty]: "• Medium" in color: Easy green, Medium yellow, Hard red (scanner results).
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.showMatch = false,
    this.showNutrition = false,
    this.showDot = false,
    this.showTimeChip = false,
    this.colorDifficulty = false,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final bool showMatch;
  final bool showNutrition;
  final bool showDot;
  final bool showTimeChip;
  final bool colorDifficulty;

  static Color _difficultyColor(String difficulty) => switch (difficulty.toLowerCase()) {
        'easy' => const Color(0xFF2E9E4F),
        'hard' => kRed,
        _ => const Color(0xFFB5A200),
      };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: kSurface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: kFieldBorder)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: Stack(
                  children: [
                    AppImage(recipe.imagePath, height: 130, width: double.infinity),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          PhotoBadge(recipe.timeLabel),
                          if (showMatch) ...[
                            const SizedBox(height: 4),
                            PhotoBadge(
                              '${recipe.matchPercent}% match',
                              color: recipe.isFlagged ? kRed : const Color(0xFF2E9E4F),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kTextDark)),
                    const SizedBox(height: 4),
                    if (showNutrition)
                      _NutritionRow(recipe: recipe)
                    else
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: '${recipe.calories} cal  '),
                          TextSpan(
                            text: '•  ${recipe.difficultyLabel}',
                            style: colorDifficulty ? TextStyle(color: _difficultyColor(recipe.difficulty)) : null,
                          ),
                        ]),
                        style: TextStyle(fontSize: 15, color: kHint),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final l in recipe.labels) TagChip(l),
                              for (final w in recipe.redTags) TagChip.warning(w),
                            ],
                          ),
                        ),
                        if (showTimeChip) ...[const SizedBox(width: 6), TagChip(recipe.timeLabel)],
                        if (showDot) ...[
                          const SizedBox(width: 6),
                          CircleAvatar(radius: 6, backgroundColor: recipe.isFlagged ? kRed : const Color(0xFF4CAF50)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NutritionRow extends StatelessWidget {
  const _NutritionRow({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, String value) => Padding(
          padding: const EdgeInsets.only(right: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: kHint)),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        );
    return Row(children: [
      cell('Calories', '${recipe.calories}'),
      cell('Protein', '${recipe.protein.round()}g'),
      cell('Fiber', '${recipe.fiber.round()}g'),
    ]);
  }
}
