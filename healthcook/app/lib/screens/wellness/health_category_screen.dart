import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/recipe.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/tag_chip.dart';
import 'wellness_widgets.dart';

/// Figma "Wellness Tab": opened from a health category, e.g. High-Fiber Veggie Recipes.
/// Shows the recipes, the related health risks, healthy practices and the disclaimer.
/// Open it with: Navigator.pushNamed(context, Routes.healthCategory, arguments: category)
class HealthCategoryScreen extends StatelessWidget {
  const HealthCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const guide = DummyData.diabetes;
    final category = ModalRoute.of(context)?.settings.arguments as HealthCategory? ?? guide.categories[1];
    final recipes = DummyData.recipesNamed(category.recipeNames);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackLink()),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                border: Border.all(color: kMintBorder, width: 1.5),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Text(category.pageTitle,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: kMintBorder, width: 1.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(category.intro, style: const TextStyle(fontSize: 15)),
            ),
            const SizedBox(height: 20),
            // Web: a grid of bigger cards (Figma). Phone: a side-scrolling row whose height follows the
            // tallest card, so there is no empty space.
            if (isWide(context))
              CardGrid(minCardWidth: 220, children: [for (final r in recipes) _MiniRecipeCard(recipe: r, width: null)])
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final r in recipes) ...[
                        if (r != recipes.first) const SizedBox(width: 14),
                        _MiniRecipeCard(recipe: r),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const HealthRiskList(guide: guide),
            const SizedBox(height: 12),
            const HealthyPracticesList(guide: guide),
            const SizedBox(height: 16),
            const DisclaimerBanner(),
          ],
        ),
      ),
    );
  }
}

/// Small recipe card: photo with time and likes, "Safe & Healthy", rating, and nutrition.
class _MiniRecipeCard extends StatelessWidget {
  const _MiniRecipeCard({required this.recipe, this.width = 175});
  final Recipe recipe;
  final double? width; // null: as wide as the grid cell (web)

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, String value) => Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Text(label, style: TextStyle(fontSize: 9, color: kHint)),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );

    return SizedBox(
      width: width,
      child: Material(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kFieldBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Stack(
                    children: [
                      AppImage(recipe.imagePath, height: width == null ? 150 : 90, width: double.infinity),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            PhotoBadge('${recipe.prepMinutes} min', icon: Icons.alarm),
                            const SizedBox(height: 4),
                            PhotoBadge('${recipe.likes}', icon: Icons.favorite, color: kTagGreen),
                          ],
                        ),
                      ),
                      if (!recipe.isFlagged)
                        const Positioned(
                          left: 6,
                          bottom: 6,
                          child: PhotoBadge('Safe & Healthy', color: Color(0xFF2E9E6A)),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recipe.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      Row(children: [
                        const Icon(Icons.star, size: 14, color: Color(0xFFF5B301)),
                        Text(' ${recipe.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('${recipe.reviewCount} reviews',
                              overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9, color: kHint)),
                        ),
                        Text(recipe.difficultyLabel, style: TextStyle(fontSize: 9, color: kHint)),
                      ]),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          cell('Calories', '${recipe.calories}'),
                          cell('Protein', '${recipe.protein.round()}g'),
                          cell('Fat', '${recipe.fat.round()}g'),
                          cell('Carbs', '${recipe.carbs.round()}g'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
