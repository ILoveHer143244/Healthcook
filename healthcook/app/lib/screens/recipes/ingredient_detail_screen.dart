import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/routes.dart';
import '../../core/responsive.dart';
import '../../models/ingredient.dart';
import '../../models/recipe.dart';
import '../../services/dummy_data.dart';
import '../../services/healthcook_api.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/nutrition_table.dart';
import '../../widgets/tag_chip.dart';

/// Figma "Ingredients Information after click".
/// Open it with: Navigator.pushNamed(context, Routes.ingredientDetail, arguments: ingredient)
/// It shows the ingredient it was given at once, then loads it from the backend (GET /api/ingredients/:id):
/// the description, nutrition per 100 g, allergens, and the recipes that use it.
class IngredientDetailScreen extends StatefulWidget {
  const IngredientDetailScreen({super.key});

  @override
  State<IngredientDetailScreen> createState() => _IngredientDetailScreenState();
}

class _IngredientDetailScreenState extends State<IngredientDetailScreen> {
  Ingredient? _given;
  late Future<Ingredient> _full;
  late Future<List<Recipe>> _recipes;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_given == null) {
      _given = ModalRoute.of(context)?.settings.arguments as Ingredient? ?? DummyData.ingredients.first;
      _full = HealthCookApi.instance.ingredientDetail(_given!);
      _recipes = HealthCookApi.instance.recipes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Ingredient>(
      future: _full,
      builder: (context, snap) =>
          _page(snap.data ?? _given!, loading: !snap.hasData && !snap.hasError, error: snap.error),
    );
  }

  Widget _page(Ingredient ingredient, {required bool loading, Object? error}) {
    final n = ingredient.per100g;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          maxWidth: 900,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackLink()),
            Center(
              child: Container(
                width: 110,
                height: 110,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: Color(0xFF4ED6A8), shape: BoxShape.circle),
                child: ClipOval(child: AppImage(ingredient.imagePath, fit: BoxFit.contain)),
              ),
            ),
            const SizedBox(height: 12),
            Text(ingredient.name,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            if (ingredient.category.isNotEmpty)
              Text(Ingredient.categoryLabel(ingredient.category),
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: kTextGrey)),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final t in ingredient.tags) TagChip(t, color: const Color(0xFF4ED6A8), fontSize: 10),
                for (final a in ingredient.allergens) TagChip.warning('Contains ${allergenLabel(a)}'),
              ],
            ),
            if (loading) ...[const SizedBox(height: 10), LinearProgressIndicator(color: kGreen, minHeight: 2)],
            if (error != null) ...[
              const SizedBox(height: 10),
              Text('Could not load the ingredient: $error', style: TextStyle(fontSize: 12, color: kRed)),
            ],
            const SizedBox(height: 20),
            _GuideCard(ingredient: ingredient),
            if (ingredient.benefits.isNotEmpty) ...[
              const SizedBox(height: 24),
              _BenefitsBox(benefits: ingredient.benefits),
            ],
            const SizedBox(height: 28),
            if (n != null) ...[
              NutritionTable(nutrition: n),
              if (ingredient.isApproximate)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Approximate values, from PhilFCT / USDA.',
                      style: TextStyle(fontSize: 12, color: kTextGrey, fontStyle: FontStyle.italic)),
                ),
            ] else
              Text('No nutrition information for this ingredient yet.', style: TextStyle(color: kTextGrey)),
            if (ingredient.recipeIds.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text('Recipes with ${ingredient.name}',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kTextDark)),
              const SizedBox(height: 10),
              FutureBuilder<List<Recipe>>(
                future: _recipes,
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox();
                  final used = snap.data!.where((r) => ingredient.recipeIds.contains(r.id)).toList();
                  return CardGrid(
                    phoneGap: 10,
                    spacing: 14,
                    children: [for (final r in used) _RecipeLink(recipe: r)],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "crustacean" -> "shellfish (crustacean)", "wheat/gluten" -> "wheat (gluten)"
String allergenLabel(String a) => switch (a) {
      'crustacean' => 'shellfish (crustacean)',
      'mollusc' => 'shellfish (mollusc)',
      'wheat/gluten' => 'wheat (gluten)',
      _ => a,
    };

/// A recipe that uses the ingredient: name, calories and time; "May not suit you" when flagged.
class _RecipeLink extends StatelessWidget {
  const _RecipeLink({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: kSurface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: kFieldBorder)),
          child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: AppImage(recipe.imagePath, width: 48, height: 48)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(
                    recipe.isFlagged ? 'May not suit you' : '${recipe.calories} cal • ${recipe.timeLabel}',
                    style: TextStyle(fontSize: 12, color: recipe.isFlagged ? kRed : kTextGrey),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: kHint),
          ]),
        ),
      ),
    );
  }
}

/// "Spring Onion Guide & Wellness Tips" card with "see more", Storage Tip and Diabetic Tip.
class _GuideCard extends StatefulWidget {
  const _GuideCard({required this.ingredient});
  final Ingredient ingredient;

  @override
  State<_GuideCard> createState() => _GuideCardState();
}

class _GuideCardState extends State<_GuideCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final i = widget.ingredient;
    final text = [i.description, i.guide].where((t) => t.isNotEmpty).join('\n\n');
    final isLong = text.length > 180;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: kMintBorder),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${i.name} Guide & Wellness Tips', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (text.isEmpty) Text('No description yet.', style: TextStyle(fontSize: 15, color: kTextGrey)),
          if (text.isNotEmpty)
            Text(
              text,
              maxLines: _expanded || !isLong ? null : 5,
              overflow: _expanded || !isLong ? null : TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, height: 1.3),
            ),
          if (isLong)
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'see less' : 'see more',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          if (i.storageTip != null) _tip(Icons.donut_large, const Color(0xFF3DAA4F), 'Storage Tip:', i.storageTip!),
          if (i.diabeticTip != null)
            _tip(Icons.lightbulb_outline, const Color(0xFFE9B949), 'Diabetic Tip:', i.diabeticTip!),
        ],
      ),
    );
  }

  Widget _tip(IconData icon, Color color, String title, String text) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 3), child: Icon(icon, size: 16, color: color)),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: text),
                ]),
                style: const TextStyle(fontSize: 16, height: 1.3),
              ),
            ),
          ],
        ),
      );
}

/// Green "Essential Health Benefits" box.
class _BenefitsBox extends StatelessWidget {
  const _BenefitsBox({required this.benefits});
  final List<HealthBenefit> benefits;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      decoration: BoxDecoration(color: kMintBox, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.spa, color: Color(0xFF2E9E4F)),
              SizedBox(width: 8),
              Flexible(
                child: Text('Essential Health Benefits', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          for (final b in benefits)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.eco, size: 20, color: Color(0xFF2E9E4F)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${b.title}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: b.text),
                      ]),
                      style: const TextStyle(fontSize: 16, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
