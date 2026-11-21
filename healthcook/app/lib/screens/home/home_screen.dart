import 'package:flutter/material.dart';
import '../../core/app_shell.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../widgets/back_link.dart';
import '../../widgets/recipe_card.dart';

/// Figma "home": condition card (tips, good foods, foods to avoid), quick actions,
/// "Meals that are good for you" and "Featured Recipes".
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Later: the user's saved condition from their profile.
    const guide = DummyData.diabetes;
    final goodForYou = DummyData.recipesNamed(DummyData.goodForYouNames);
    final featured = DummyData.recipesNamed(DummyData.featuredNames);
    void openRecipe(Object recipe) => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              const Text('Home', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: kTextDark)),
              const SizedBox(height: 4),
              const Text('Ready to cook something healthy and delicious?',
                  style: TextStyle(fontSize: 15, color: kTextGrey)),
              const SizedBox(height: 16),
              const _ConditionCard(guide: guide),
              const SizedBox(height: 28),
              const _QuickActions(),
              const SizedBox(height: 28),
              const SectionHeader('Meals that are good for you', subtitle: 'Ready in 20 minutes or less'),
              const SizedBox(height: 12),
              for (final r in goodForYou) ...[
                RecipeCard(recipe: r, showTimeChip: true, onTap: () => openRecipe(r)),
                const SizedBox(height: 20),
              ],
              SectionHeader(
                'Featured Recipes',
                actionLabel: 'View All',
                onAction: () => AppShell.goToTab(context, AppTab.recipes),
              ),
              const SizedBox(height: 8),
              // Side-scrolling row. Its height follows the tallest card, so there is no empty space.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final r in featured) ...[
                        if (r != featured.first) const SizedBox(width: 14),
                        SizedBox(width: 300, child: RecipeCard(recipe: r, onTap: () => openRecipe(r))),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mint card with the user's condition, a tip, good foods and foods to avoid.
class _ConditionCard extends StatelessWidget {
  const _ConditionCard({required this.guide});
  final ConditionGuide guide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        border: Border.all(color: kMintBorder, width: 1.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(guide.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: kRed)),
          Text('${guide.name} · ${guide.tagline}', style: const TextStyle(fontSize: 10, color: kTextGrey)),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Tips: ', style: TextStyle(color: Color(0xFFD9822B), fontWeight: FontWeight.w600)),
              TextSpan(text: guide.tip),
            ]),
            style: const TextStyle(fontSize: 16, color: kTextDark),
          ),
          const SizedBox(height: 20),
          _FoodList(title: 'GOOD FOODS', color: const Color(0xFF3DAA4F), foods: guide.goodFoods),
          const SizedBox(height: 16),
          _FoodList(title: 'AVOID THESE', color: kRed, foods: guide.avoidFoods, isAvoid: true),
        ],
      ),
    );
  }
}

/// "GOOD FOODS" or "AVOID THESE" with three foods and a "See more" that shows the rest.
class _FoodList extends StatefulWidget {
  const _FoodList({
    required this.title,
    required this.color,
    required this.foods,
    this.isAvoid = false,
  });

  final String title;
  final Color color;
  final List<FoodTip> foods;
  final bool isAvoid;

  @override
  State<_FoodList> createState() => _FoodListState();
}

class _FoodListState extends State<_FoodList> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final shown = _expanded ? widget.foods : widget.foods.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.color, letterSpacing: 0.3)),
        const SizedBox(height: 8),
        for (final f in shown)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: widget.isAvoid ? kRedSoft : kMintBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(f.reason, style: const TextStyle(fontSize: 12, color: kTextGrey)),
              ],
            ),
          ),
        if (widget.foods.length > 3)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(foregroundColor: widget.color, padding: EdgeInsets.zero),
            child: Text(_expanded ? 'See less' : 'See more',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

/// The four big buttons: Browse Recipes, Scan Food, Meal Plan, Wellness.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    const actions = [
      (AppTab.recipes, 'Browse Recipes', 'Explore Recipes', Icons.search, Color(0xFFC8F2D6), Color(0xFF3DAA4F)),
      (AppTab.scan, 'Scan Food', 'AI recognition', Icons.camera_alt_outlined, Color(0xFFCFE3FA), Color(0xFF2F6FCB)),
      (AppTab.mealPlan, 'Meal Plan', 'Weekly planning', Icons.lightbulb_outline, Color(0xFFE3D2F7), Color(0xFF7E57C2)),
      (AppTab.wellness, 'Wellness', 'Track progress', Icons.trending_up, Color(0xFFFAD0D0), kRed),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 24,
      crossAxisSpacing: 28,
      childAspectRatio: 1.1,
      children: [
        for (final a in actions)
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => AppShell.goToTab(context, a.$1),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: kFieldBorder, width: 1.5),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(radius: 17, backgroundColor: a.$5, child: Icon(a.$4, size: 18, color: a.$6)),
                    const SizedBox(height: 10),
                    Text(a.$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextDark)),
                    const SizedBox(height: 4),
                    Text(a.$3, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: kTextGrey)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
