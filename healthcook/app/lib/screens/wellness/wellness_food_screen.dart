import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/recipe.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../services/healthcook_api.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/back_link.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/load_state.dart';

/// A food from the Home "GOOD FOODS" / "AVOID THESE" lists, with the user's condition.
typedef HomeFood = ({FoodTip tip, String condition, bool avoid});

/// Figma food screen, e.g. "Oatmeal - Good for your Heart": why it helps and dishes to try.
/// Tap a dish to open its recipe (ingredients, cooking steps and nutrition).
/// Open it with: Navigator.pushNamed(context, Routes.wellnessFood, arguments: food)
/// or, to show where the user came from: arguments: (food: food, from: 'Kidney Disease')
/// or, from Home: arguments: (tip: foodTip, condition: 'Diabetes', avoid: false)
class WellnessFoodScreen extends StatelessWidget {
  const WellnessFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is HomeFood) return _HomeFoodPage(food: args);

    final (food, from) = switch (args) {
      (food: WellnessFood f, from: String s) => (f, s),
      WellnessFood f => (f, null),
      _ => (DummyData.wellnessFoods[2], null),
    };

    return _FoodPage(
      back: from == null ? 'Back' : 'Back to $from',
      name: food.name,
      subtitle: 'Good for your ${food.goodFor}',
      whyTitle: 'Why it helps',
      why: food.whyItHelps,
      dishesTitle: 'Also try these ${food.name} dishes',
      dishes: [for (final dish in food.dishes) _DishTile(name: dish, recipe: DummyData.recipeNamed(dish))],
    );
  }
}

/// A Home food: the reason from the condition card, and the recipes that use it (from the backend,
/// with this user's warnings). Tapping a recipe opens how to cook it.
class _HomeFoodPage extends StatefulWidget {
  const _HomeFoodPage({required this.food});
  final HomeFood food;

  @override
  State<_HomeFoodPage> createState() => _HomeFoodPageState();
}

class _HomeFoodPageState extends State<_HomeFoodPage> {
  late Future<List<Recipe>> _recipes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _recipes = HealthCookApi.instance.recipes().then(_using);

  /// "Ampalaya (Bitter Melon)" -> "Ampalaya"
  String get _shortName => widget.food.tip.name.split(' (').first.trim();

  /// "Ampalaya (Bitter Melon)" -> ["ampalaya", "bitter melon"]: a recipe uses the food when its name or one
  /// of its ingredients contains one of these words.
  List<String> get _searchWords {
    final m = RegExp(r'^(.*?)\s*\((.*)\)\s*$').firstMatch(widget.food.tip.name);
    final words = m == null ? [widget.food.tip.name] : [m.group(1)!, m.group(2)!];
    return [
      for (final w in words)
        if (w.trim().isNotEmpty) w.trim().toLowerCase()
    ];
  }

  List<Recipe> _using(List<Recipe> all) {
    final words = _searchWords;
    bool has(String text) => words.any((w) => text.toLowerCase().contains(w));
    return [
      for (final r in all)
        if (has(r.name) || r.ingredients.any(has)) r
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.food;
    return _FoodPage(
      back: 'Back to Home',
      name: f.tip.name,
      subtitle: f.avoid ? 'Limit this if you have ${f.condition}' : 'Good for ${f.condition}',
      whyTitle: f.avoid ? 'Why to limit it' : 'Why it helps',
      whyColor: f.avoid ? kRed : null,
      why: f.tip.reason,
      dishesTitle: f.avoid ? 'Dishes with $_shortName' : 'How to cook $_shortName',
      dishes: [
        FutureBuilder<List<Recipe>>(
          future: _recipes,
          builder: (context, snap) {
            if (snap.hasError) return ErrorView(message: snap.error.toString(), onRetry: () => setState(_load));
            if (!snap.hasData) return const LoadingView(padding: 24);
            final recipes = snap.data!;
            if (recipes.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text('No $_shortName recipe yet. Dishes will show here when they are added.',
                    style: TextStyle(fontSize: 15, color: kTextGrey)),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('Tap a dish to see its ingredients and cooking steps.',
                      style: TextStyle(fontSize: 13, color: kTextGrey)),
                ),
                for (final r in recipes) _DishTile(name: r.name, recipe: r, showWarning: true),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The shared layout: logo, back link, name, "Why it helps", the dishes and the disclaimer.
class _FoodPage extends StatelessWidget {
  const _FoodPage({
    required this.back,
    required this.name,
    required this.subtitle,
    required this.whyTitle,
    required this.why,
    required this.dishesTitle,
    required this.dishes,
    this.whyColor,
  });

  final String back;
  final String name;
  final String subtitle;
  final String whyTitle;
  final Color? whyColor; // null: green
  final String why;
  final String dishesTitle;
  final List<Widget> dishes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: PageList(
            maxWidth: 960,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              if (!isWide(context)) const AppLogo(), // the web sidebar already shows it
              Align(alignment: Alignment.centerLeft, child: BackLink(label: back)),
              const SizedBox(height: 10),
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              Text(subtitle, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              Text(whyTitle,
                  style: TextStyle(
                      fontSize: 21, color: whyColor ?? pick(const Color(0xFF3D8B2F), const Color(0xFF7CC46A)))),
              const SizedBox(height: 10),
              Text(why, style: TextStyle(fontSize: 15, color: kTextGrey, height: 1.4)),
              const SizedBox(height: 24),
              Text(dishesTitle, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 16),
              ...dishes,
              const SizedBox(height: 16),
              const DisclaimerBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

/// One dish. Opens its recipe when there is one; [showWarning] adds "May not suit you" for flagged recipes.
class _DishTile extends StatelessWidget {
  const _DishTile({required this.name, required this.recipe, this.showWarning = false});
  final String name;
  final Recipe? recipe;
  final bool showWarning;

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: kSurface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: r == null ? null : () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: r),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: kHint),
            ),
            child: Row(children: [
              CircleAvatar(radius: 5, backgroundColor: kOrange),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 18)),
                    if (showWarning && r != null && r.isFlagged)
                      Text('May not suit you', style: TextStyle(fontSize: 13, color: kRed))
                    else if (showWarning && r != null)
                      Text('${r.calories} cal • ${r.timeLabel}', style: TextStyle(fontSize: 13, color: kTextGrey)),
                  ],
                ),
              ),
              if (r != null) Icon(Icons.chevron_right, color: kHint),
            ]),
          ),
        ),
      ),
    );
  }
}
