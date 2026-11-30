import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../models/ingredient.dart';
import '../../models/recipe.dart';
import '../../services/healthcook_api.dart';
import '../../services/session.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/load_state.dart';
import '../../widgets/recipe_card.dart';

/// Figma "Recipe": search, filters, Popular Ingredients, and the recipe list.
/// Tap an ingredient -> Ingredient Information. Tap a recipe -> Recipe detail.
/// The recipes come from the backend with this user's warnings (GET /api/recipes); search and filters
/// work on the phone. The ingredients come from the backend too (GET /api/ingredients); "View All" opens the
/// All Ingredients page.
class RecipeLibraryScreen extends StatefulWidget {
  const RecipeLibraryScreen({super.key});

  @override
  State<RecipeLibraryScreen> createState() => _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  String _search = '';
  String? _foodType;
  String? _dietType;
  String? _sortBy;
  late final Future<List<Ingredient>> _ingredients = HealthCookApi.instance.ingredients();
  late Future<List<Recipe>> _all;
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
    _all = HealthCookApi.instance.recipes();
  }

  void _onSession() {
    if (Session.instance.healthVersion != _loadedFor) setState(_load);
  }

  /// Popular Ingredients: these first (sample data names and backend names), then others that have a description.
  static const _popularNames = [
    'spring onion',
    'green onion / scallion',
    'oil',
    'cooking oil',
    'baking powder',
    'cabbage',
    'onion',
    'garlic',
    'eggplant',
    'bell pepper',
  ];

  static List<Ingredient> _popular(List<Ingredient> all, int count) {
    final named = [for (final n in _popularNames) ...all.where((i) => i.name.toLowerCase() == n)];
    final others = all.where((i) => !named.contains(i) && i.description.isNotEmpty);
    return [...named, ...others].take(count).toList();
  }

  /// "Low-Sodium" (computed label) and "Low Sodium" (filter) are the same thing.
  static String _norm(String s) => s.toLowerCase().replaceAll('-', ' ');

  static const _foodTypes = ['Main dish', 'Breakfast'];
  static const _dietTypes = ['Vegetarian', 'Low Carb', 'Low Sodium', 'High Protein', 'High Fiber', 'Gluten Free'];
  static const _sortOptions = ['Best match', 'Lowest calories', 'Quickest'];

  List<Recipe> _filter(List<Recipe> all) {
    final query = _search.trim().toLowerCase();
    final list = all.where((r) {
      final matchesSearch = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.ingredients.any((i) => i.toLowerCase().contains(query));
      final matchesFood = _foodType == null || r.course == _foodType;
      final matchesDiet = _dietType == null || r.labels.any((l) => _norm(l) == _norm(_dietType!));
      return matchesSearch && matchesFood && matchesDiet;
    }).toList();
    switch (_sortBy) {
      case 'Lowest calories':
        list.sort((a, b) => a.calories.compareTo(b.calories));
      case 'Quickest':
        list.sort((a, b) => a.prepMinutes.compareTo(b.prepMinutes));
      default: // Best match: recipes that suit the user first
        list.sort(
            (a, b) => a.isFlagged == b.isFlagged ? b.matchPercent.compareTo(a.matchPercent) : (a.isFlagged ? 1 : -1));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context); // web: 4 ingredients per row, recipes in a grid

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: PageList(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              Text('Recipe Library',
                  style: TextStyle(fontSize: wide ? 28 : 22, fontWeight: FontWeight.w700, color: kTextDark)),
              Text('Discover healthy recipes tailored to your Health Conditions and Allergies.',
                  style: TextStyle(fontSize: 12, color: kTextGrey)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'Search recipes, ingredients',
                  hintStyle: TextStyle(color: kHint),
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: kSurface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: kFieldBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: kGreen, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _FilterButton(
                      label: 'Food Type',
                      value: _foodType,
                      options: _foodTypes,
                      onSelected: (v) => setState(() => _foodType = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FilterButton(
                      label: 'Diet Type',
                      value: _dietType,
                      options: _dietTypes,
                      onSelected: (v) => setState(() => _dietType = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FilterButton(
                      label: 'Sort By',
                      value: _sortBy,
                      options: _sortOptions,
                      onSelected: (v) => setState(() => _sortBy = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SectionHeader(
                'Popular Ingredients',
                actionLabel: 'View All',
                onAction: () => Navigator.pushNamed(context, Routes.ingredientList),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Ingredient>>(
                future: _ingredients,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Text('Could not load the ingredients: ${snap.error}',
                        style: TextStyle(color: kRed, fontSize: 12));
                  }
                  if (!snap.hasData) return const LoadingView(padding: 24);
                  return GridView.count(
                    crossAxisCount: wide ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 20,
                    crossAxisSpacing: wide ? 28 : 40,
                    childAspectRatio: wide ? 1.6 : 1,
                    padding: EdgeInsets.symmetric(horizontal: wide ? 0 : 12),
                    children: [for (final i in _popular(snap.data!, wide ? 8 : 4)) IngredientTile(ingredient: i)],
                  );
                },
              ),
              const SizedBox(height: 20),
              FutureBuilder<List<Recipe>>(
                future: _all,
                builder: (context, snap) {
                  if (snap.hasError) return ErrorView(message: snap.error.toString(), onRetry: () => setState(_load));
                  if (!snap.hasData) return const LoadingView();
                  final recipes = _filter(snap.data!);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Found ${recipes.length} recipes · Red badge = not recommended for you',
                        style: TextStyle(fontSize: 12, color: kTextDark),
                      ),
                      const SizedBox(height: 12),
                      CardGrid(
                        children: [
                          for (final r in recipes)
                            RecipeCard(
                              recipe: r,
                              showMatch: r.matchPercent > 0, // match % only exists after a scan
                              showNutrition: true,
                              showDot: true,
                              onTap: () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: r),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green square with the ingredient picture in a white circle and its name.
class IngredientTile extends StatelessWidget {
  const IngredientTile({super.key, required this.ingredient});
  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kTileGreen,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.pushNamed(context, Routes.ingredientDetail, arguments: ingredient),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    clipBehavior: Clip.antiAlias,
                    padding: const EdgeInsets.all(6),
                    child: ClipOval(child: AppImage(ingredient.imagePath, fit: BoxFit.contain)),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ingredient.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Food Type ⌄" button. Shows a menu; the chosen value replaces the label. "All" clears it.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.label, required this.value, required this.options, required this.onSelected});

  final String label;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (v) => onSelected(v == 'All' ? null : v),
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'All', child: Text('All')),
        for (final o in options) PopupMenuItem(value: o, child: Text(o)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: value == null ? kSurface : kMint,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kFieldBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(value ?? label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }
}
