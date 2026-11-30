import 'package:flutter/material.dart';
import '../../core/app_shell.dart';
import '../../core/responsive.dart';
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
    final wide = isWide(context);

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
            child: PageList(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                // Web (Figma): "Good Evening, Cris Banquil" / "Personalized for your Diabetes".
                Text(wide ? _greeting() : 'Home',
                    style: TextStyle(fontSize: wide ? 32 : 28, fontWeight: FontWeight.w600, color: kTextDark)),
                const SizedBox(height: 4),
                Text(
                    wide && conditions.isNotEmpty
                        ? 'Personalized for your ${conditions.join(', ')}'
                        : 'Ready to cook something healthy and delicious?',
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
                        CardGrid(
                          phoneGap: 20,
                          children: [
                            for (final r in goodForYou)
                              RecipeCard(recipe: r, showTimeChip: true, onTap: () => openRecipe(r)),
                          ],
                        ),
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

  /// "Good Morning, Cris Banquil"
  static String _greeting() {
    final hour = DateTime.now().hour;
    final part = hour < 12 ? 'Morning' : (hour < 18 ? 'Afternoon' : 'Evening');
    final name = Session.instance.user?.fullName ?? '';
    return name.isEmpty ? 'Good $part' : 'Good $part, $name';
  }
}

/// The mint card with the user's condition, a tip, good foods and foods to avoid.
/// On the website GOOD FOODS and AVOID THESE are side by side.
class _ConditionCard extends StatelessWidget {
  const _ConditionCard({required this.guide});
  final ConditionGuide guide;

  @override
  Widget build(BuildContext context) {
    final good =
        _FoodList(title: 'GOOD FOODS', color: const Color(0xFF3DAA4F), foods: guide.goodFoods, condition: guide.name);
    final avoid =
        _FoodList(title: 'AVOID THESE', color: kRed, foods: guide.avoidFoods, condition: guide.name, isAvoid: true);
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
          if (isWide(context))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: good),
                const SizedBox(width: 40),
                Expanded(child: avoid),
              ],
            )
          else ...[
            good,
            const SizedBox(height: 16),
            avoid,
          ],
        ],
      ),
    );
  }
}

/// "GOOD FOODS" or "AVOID THESE" with three foods and a "See more" that shows the rest.
/// Tapping a food opens its page: why it helps (or why to limit it) and the dishes to cook with it.
class _FoodList extends StatefulWidget {
  const _FoodList({
    required this.title,
    required this.color,
    required this.foods,
    required this.condition,
    this.isAvoid = false,
  });

  final String title;
  final Color color;
  final List<FoodTip> foods;
  final String condition; // "Diabetes"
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
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: kSurface,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.pushNamed(
                  context,
                  Routes.wellnessFood,
                  arguments: (tip: f, condition: widget.condition, avoid: widget.isAvoid),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: widget.isAvoid ? kRedSoft : kMintBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(f.reason, style: TextStyle(fontSize: 12, color: kTextGrey)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 20, color: kHint),
                    ],
                  ),
                ),
              ),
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
      (
        AppTab.recipes,
        'Browse Recipes',
        'Explore Recipes',
        Icons.search,
        const Color(0xFFC8F2D6),
        const Color(0xFF3DAA4F)
      ),
      (
        AppTab.scan,
        'Scan Food',
        'AI recognition',
        Icons.camera_alt_outlined,
        const Color(0xFFCFE3FA),
        const Color(0xFF2F6FCB)
      ),
      (
        AppTab.mealPlan,
        'Meal Plan',
        'Weekly planning',
        Icons.lightbulb_outline,
        const Color(0xFFE3D2F7),
        const Color(0xFF7E57C2)
      ),
      (AppTab.wellness, 'Wellness', 'Track progress', Icons.trending_up, const Color(0xFFFAD0D0), kRed),
    ];
    final wide = isWide(context); // web: the four in one row
    return GridView(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: wide ? 4 : 2,
        mainAxisSpacing: 24,
        crossAxisSpacing: 28,
        childAspectRatio: 1.1,
        mainAxisExtent: wide ? 150 : null, // web: same height at any window width
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final a in actions) _action(context, a, wide),
      ],
    );
  }

  Widget _action(BuildContext context, (int, String, String, IconData, Color, Color) a, bool wide) {
    final label = Text(a.$2,
        textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextDark));
    return Material(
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
              // Web: one line, made smaller when the tile is narrow.
              if (wide) FittedBox(fit: BoxFit.scaleDown, child: label) else label,
              const SizedBox(height: 4),
              Text(a.$3, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: kTextGrey)),
            ],
          ),
        ),
      ),
    );
  }
}
