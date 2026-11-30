import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/routes.dart';
import '../../core/responsive.dart';
import '../../models/recipe.dart';
import '../../services/dummy_data.dart';
import '../../services/healthcook_api.dart';
import '../../services/meal_plan_store.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/day_meal_picker.dart';
import '../../widgets/load_state.dart';
import '../../widgets/nutrition_table.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/tag_chip.dart';
import '../../widgets/warning_banner.dart';

/// Figma "recipe after click in recipes library".
/// Open it with: Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe)
/// It shows the recipe it was given at once, then loads the full recipe from the backend
/// (GET /api/recipes/:id: steps, amounts, and this user's warnings).
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int _tab = 0; // 0 Ingredients, 1 Instructions, 2 Nutrition
  Recipe? _given;
  Future<Recipe>? _full;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_given == null) {
      _given = ModalRoute.of(context)?.settings.arguments as Recipe? ?? DummyData.recipes[6];
      _full = HealthCookApi.instance.recipeDetail(_given!);
    }
  }

  /// Opens cooking mode with the full recipe (its steps). Full screen: above the bottom bar / sidebar.
  Future<void> _startCooking(Recipe shown) async {
    var recipe = shown;
    try {
      recipe = await _full!;
    } catch (_) {} // could not load: use the recipe the screen was opened with
    if (!mounted) return;
    if (recipe.steps.isEmpty) {
      showMessage(context, 'This recipe has no cooking steps yet.');
      return;
    }
    Navigator.of(context, rootNavigator: true).pushNamed(Routes.cookingMode, arguments: recipe);
  }

  Future<void> _addToMealPlan(Recipe recipe) async {
    final choice = await showDayMealPicker(context);
    if (choice == null || !mounted) return;
    final day = choice['dayOfWeek']! as int;
    final meal = choice['mealType']! as String;
    try {
      // The backend's recipe (its id), not the sample one a Wellness page may have opened this screen with.
      var target = recipe;
      try {
        target = await _full!;
      } catch (_) {} // could not load: use the recipe the screen was opened with
      final warnings = await MealPlanStore.instance.set(day, meal, target);
      if (!mounted) return;
      final where = '${MealPlanStore.dayNames[day]} ${meal[0].toUpperCase()}${meal.substring(1)}';
      showMessage(context, warnings.isEmpty ? 'Added to $where' : 'Added to $where. Note: it may not suit you.');
    } catch (e) {
      if (mounted) showMessage(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Recipe>(
      future: _full,
      builder: (context, snap) =>
          _page(snap.data ?? _given!, loading: !snap.hasData && !snap.hasError, error: snap.error),
    );
  }

  Widget _page(Recipe recipe, {required bool loading, Object? error}) {
    // Web (Figma): the recipe in a big card, Start Cooking / Add to Meal Plan at the bottom.
    final wide = isWide(context);
    final buttons = Row(
      children: [
        Expanded(
          child: PillButton(
            label: 'Start Cooking',
            onPressed: () => _startCooking(recipe),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: PillButton(
            label: 'Add to Meal Plan',
            style: PillStyle.grey,
            onPressed: () => _addToMealPlan(recipe),
          ),
        ),
      ],
    );
    final content = <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AppImage(recipe.imagePath, height: wide ? 340 : 200, width: double.infinity),
      ),
      const SizedBox(height: 16),
      if (!wide) ...[buttons, const SizedBox(height: 16)],
      Text(recipe.name, style: TextStyle(fontSize: wide ? 28 : 22, fontWeight: FontWeight.w700, color: kTextDark)),
      if (recipe.description.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(recipe.description, style: TextStyle(fontSize: 15, color: kTextGrey, height: 1.4)),
      ],
      const SizedBox(height: 14),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _InfoBox('Cook Time', '${recipe.prepMinutes} min'),
          _InfoBox('Serving', '${recipe.servings}'),
          _InfoBox('Difficulty', recipe.difficultyLabel),
          _InfoBox('Sodium', '${recipe.sodium.round()}mg'),
          _InfoBox('Calories', '${recipe.calories}'),
          _InfoBox('Fiber', '${recipe.fiber.round()}g'),
        ],
      ),
      if (recipe.isFlagged) ...[
        const SizedBox(height: 14),
        WarningBanner(message: 'May not suit you: ${recipe.warnings.join('; ')}.'),
      ],
      if (error != null) ...[
        const SizedBox(height: 10),
        Text('Could not load the full recipe: $error', style: TextStyle(fontSize: 12, color: kRed)),
      ],
      const SizedBox(height: 20),
      _Tabs(selected: _tab, onSelected: (i) => setState(() => _tab = i)),
      const SizedBox(height: 18),
      if (loading) LinearProgressIndicator(color: kGreen, minHeight: 2),
      if (_tab == 0) ..._ingredients(recipe),
      if (_tab == 1) ..._instructions(recipe),
      if (_tab == 2) NutritionTable(nutrition: recipe.nutrition, title: 'Nutrition per serving'),
      if (wide) ...[const SizedBox(height: 28), buttons],
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          maxWidth: 960,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackLink()),
            const SizedBox(height: 8),
            if (wide)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: kFieldBorder),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: content),
              )
            else
              ...content,
          ],
        ),
      ),
    );
  }

  List<Widget> _ingredients(Recipe recipe) => [
        const Text('Ingredients List', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final i in recipe.ingredients)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              const CircleAvatar(radius: 5, backgroundColor: Color(0xFF7ED8A0)),
              const SizedBox(width: 12),
              Expanded(child: Text(i, style: const TextStyle(fontSize: 14))),
            ]),
          ),
        if (recipe.labels.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final l in recipe.labels) TagChip(l)]),
        ],
      ];

  List<Widget> _instructions(Recipe recipe) => [
        const Text('Instructions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (int i = 0; i < recipe.steps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: kGreen,
                  child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(recipe.steps[i], style: const TextStyle(fontSize: 14))),
              ],
            ),
          ),
      ];
}

/// Small bordered box, e.g. "Cook Time / 20 min".
class _InfoBox extends StatelessWidget {
  const _InfoBox(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isWide(context) ? 140 : 84,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: kTextDark),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 9, color: kHint)),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Ingredients / Instructions / Nutrition switch.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const labels = ['Ingredients', 'Instructions', 'Nutrition'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: pick(const Color(0xFFEDEDED), const Color(0xFF262626)), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: selected == i ? pick(Colors.white, const Color(0xFF3D3D3D)) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(labels[i], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
