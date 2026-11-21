import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../models/ingredient.dart';
import '../../models/recipe.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/recipe_card.dart';

/// Figma "Recipe": search, filters, Popular Ingredients, and the recipe list.
/// Tap an ingredient -> Ingredient Information. Tap a recipe -> Recipe detail.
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
  bool _showAllIngredients = false;

  static const _foodTypes = ['Main dish', 'Breakfast'];
  static const _dietTypes = ['Vegetarian', 'Low Carb', 'Low Sodium', 'High Protein', 'High Fiber', 'Gluten Free'];
  static const _sortOptions = ['Best match', 'Lowest calories', 'Quickest'];

  List<Recipe> get _recipes {
    final query = _search.trim().toLowerCase();
    final list = DummyData.recipes.where((r) {
      final matchesSearch = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.ingredients.any((i) => i.toLowerCase().contains(query));
      final matchesFood = _foodType == null || r.course == _foodType;
      final matchesDiet = _dietType == null || r.labels.contains(_dietType);
      return matchesSearch && matchesFood && matchesDiet;
    }).toList();
    switch (_sortBy) {
      case 'Lowest calories':
        list.sort((a, b) => a.calories.compareTo(b.calories));
      case 'Quickest':
        list.sort((a, b) => a.prepMinutes.compareTo(b.prepMinutes));
      default:
        list.sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final popular = DummyData.ingredientsNamed(DummyData.popularIngredientNames);
    final ingredients = _showAllIngredients ? DummyData.ingredients : popular.take(4).toList();
    final recipes = _recipes;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            children: [
              const Text('Recipe Library',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: kTextDark)),
              const Text('Discover healthy recipes tailored to your Health Conditions and Allergies.',
                  style: TextStyle(fontSize: 12, color: kTextGrey)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'Search recipes, ingredients',
                  hintStyle: const TextStyle(color: kHint),
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: kFieldBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: kGreen, width: 1.5),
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
                actionLabel: _showAllIngredients ? 'Show Less' : 'View All',
                onAction: () => setState(() => _showAllIngredients = !_showAllIngredients),
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 20,
                crossAxisSpacing: 40,
                childAspectRatio: 1,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [for (final i in ingredients) IngredientTile(ingredient: i)],
              ),
              const SizedBox(height: 20),
              Text(
                'Found ${recipes.length} recipes · Red badge = not recommended for ${DummyData.diabetes.name}',
                style: const TextStyle(fontSize: 12, color: kTextDark),
              ),
              const SizedBox(height: 12),
              for (final r in recipes) ...[
                RecipeCard(
                  recipe: r,
                  showMatch: true,
                  showNutrition: true,
                  showDot: true,
                  onTap: () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: r),
                ),
                const SizedBox(height: 16),
              ],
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
          color: value == null ? Colors.white : kMint,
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
