import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import '../../widgets/app_image.dart';
import 'admin_widgets.dart';

/// Figma "Admin Recipe": category chips, search, and a two-column grid of recipe cards.
/// "+ ADD RECIPE" and tapping a card open the recipe form.
/// Later: GET /api/admin/recipes
class AdminRecipesScreen extends StatefulWidget {
  const AdminRecipesScreen({super.key});

  @override
  State<AdminRecipesScreen> createState() => _AdminRecipesScreenState();
}

class _AdminRecipesScreenState extends State<AdminRecipesScreen> {
  String? _category; // null = ALL
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final shown = AdminDummyData.recipes
        .where((r) => _category == null || r.category == _category)
        .where((r) => r.name.toLowerCase().contains(q) || r.category.toLowerCase().contains(q))
        .toList();
    void openForm([AdminRecipe? r]) => Navigator.pushNamed(context, Routes.adminRecipeForm, arguments: r);

    return AdminShell(
      page: AdminPage.recipes,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminPageHeader(
            title: 'RECIPE',
            subtitle: 'TOTAL OF RECIPE: ${AdminDummyData.recipes.length}',
            actions: [AdminMintButton(label: 'ADD RECIPE', icon: Icons.add, onPressed: openForm)],
          ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            AdminChip(label: 'ALL', selected: _category == null, onTap: () => setState(() => _category = null)),
            for (final c in AdminDummyData.recipeCategories)
              AdminChip(label: c, selected: _category == c, onTap: () => setState(() => _category = c)),
          ]),
          const SizedBox(height: 20),
          AdminSearchField(hint: 'Search Recipes...', onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 20),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('No recipes found.', style: TextStyle(color: kTextGrey))),
            )
          else
            ResponsiveRow(
              minWidth: 330,
              children: [for (final r in shown) _RecipeCard(recipe: r, onTap: () => openForm(r))],
            ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.onTap});

  final AdminRecipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const grey = TextStyle(fontSize: 11, color: kTextGrey);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kAdminBorder),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppImage(recipe.imagePath, width: 72, height: 72),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(recipe.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(recipe.category, style: grey),
                          const SizedBox(height: 6),
                          Row(children: [
                            const Icon(Icons.schedule, size: 13, color: kTextGrey),
                            const SizedBox(width: 3),
                            Text('${recipe.minutes}m', style: grey),
                            const SizedBox(width: 10),
                            const Icon(Icons.local_fire_department_outlined, size: 13, color: kTextGrey),
                            const SizedBox(width: 3),
                            Text('${recipe.calories} Cal', style: grey),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: kAdminBorder),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Pill(recipe.difficulty, filled: true),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 4,
                        runSpacing: 4,
                        children: [for (final t in recipe.tags) _Pill(t)],
                      ),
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

/// "Easy" (mint, filled) or a tag like "Vegetarian" (white, outlined).
class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.filled = false});

  final String text;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? const Color(0xFFA8E8CF) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: filled ? const Color(0xFF6FD0AA) : kAdminBorder),
      ),
      child: Text(text,
          style: TextStyle(fontSize: 10, color: filled ? const Color(0xFF14724F) : kTextGrey)),
    );
  }
}
