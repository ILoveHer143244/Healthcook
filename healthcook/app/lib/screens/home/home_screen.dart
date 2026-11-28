import 'package:flutter/material.dart';
import '../../core/app_shell.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../models/recipe.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../services/healthcook_api.dart';
import '../../services/session.dart';
import '../../widgets/back_link.dart';
import '../../widgets/load_state.dart';
import '../../widgets/recipe_card.dart';

/// Figma "home": condition card (tips, good foods, foods to avoid), quick actions,
/// "Meals that are good for you" and "Featured Recipes".
/// The recipes come from the backend with this user's warnings (GET /api/recipes) and load again
/// when the user changes their health profile.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Recipe>> _recipes;
  int _loadedFor = -1;

  @override
  void initState() {
    super.initState();
    _load();
    Session.instance.addListener(_onSession);
  }

  @override
  void dispose() {
    Session.instance.removeListener(_onSession);
    super.dispose();
  }

  void _load() {
    _loadedFor = Session.instance.healthVersion;
    _recipes = HealthCookApi.instance.recipes();
  }

  void _onSession() {
    if (Session.instance.healthVersion != _loadedFor) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    // Wellness guides are sample content; only Diabetes has one so far.
    final conditions = Session.instance.health.conditions;
    final guide = conditions.contains(DummyData.diabetes.name) ? DummyData.diabetes : null;
    void openRecipe(Object recipe) => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: kGreen,
            onRefresh: () async {
              setState(_load);
              await _recipes.catchError((_) => <Recipe>[]);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                Text('Home', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: kTextDark)),
                const SizedBox(height: 4),
                Text('Ready to cook something healthy and delicious?',
                    style: TextStyle(fontSize: 15, color: kTextGrey)),
                const SizedBox(height: 16),
                if (guide != null) ...[_ConditionCard(guide: guide), const SizedBox(height: 28)],
                const _QuickActions(),
                const SizedBox(height: 28),
                FutureBuilder<List<Recipe>>(
                  future: _recipes,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return ErrorView(message: snap.error.toString(), onRetry: () => setState(_load));
                    }
                    if (!snap.hasData) return const LoadingView();
                    final all = snap.data!;
                    // Safe for this user and quick to make.
                    final goodForYou = all.where((r) => !r.isFlagged && r.prepMinutes <= 20).take(3).toList();
                    final featured = all.where((r) => !goodForYou.contains(r)).take(5).toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader('Meals that are good for you', subtitle: 'Ready in 20 minutes or less'),
                        const SizedBox(height: 12),
                        if (goodForYou.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Text('No quick recipes fit your health profile yet.',
                                style: TextStyle(color: kTextGrey)),
                          ),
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
                    );
                  },
                ),
              ],
            ),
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
        color: kSurface.withValues(alpha: 0.6),
        border: Border.all(color: kMintBorder, width: 1.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(guide.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: kRed)),
          Text('${guide.name} · ${guide.tagline}', style: TextStyle(fontSize: 10, color: kTextGrey)),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Tips: ', style: TextStyle(color: Color(0xFFD9822B), fontWeight: FontWeight.w600)),
              TextSpan(text: guide.tip),
            ]),
            style: TextStyle(fontSize: 16, color: kTextDark),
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
              color: kSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: widget.isAvoid ? kRedSoft : kMintBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(f.reason, style: TextStyle(fontSize: 12, color: kTextGrey)),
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
    final actions = [
      (AppTab.recipes, 'Browse Recipes', 'Explore Recipes', Icons.search, const Color(0xFFC8F2D6), const Color(0xFF3DAA4F)),
      (AppTab.scan, 'Scan Food', 'AI recognition', Icons.camera_alt_outlined, const Color(0xFFCFE3FA), const Color(0xFF2F6FCB)),
      (AppTab.mealPlan, 'Meal Plan', 'Weekly planning', Icons.lightbulb_outline, const Color(0xFFE3D2F7), const Color(0xFF7E57C2)),
      (AppTab.wellness, 'Wellness', 'Track progress', Icons.trending_up, const Color(0xFFFAD0D0), kRed),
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
            color: kSurface,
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
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextDark)),
                    const SizedBox(height: 4),
                    Text(a.$3, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: kTextGrey)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
