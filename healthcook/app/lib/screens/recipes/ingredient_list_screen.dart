import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../core/routes.dart';
import '../../models/ingredient.dart';
import '../../services/healthcook_api.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/load_state.dart';
import 'ingredient_detail_screen.dart' show allergenLabel;

/// "View All" from the Recipe Library's Popular Ingredients: every ingredient (GET /api/ingredients),
/// with search (name or description) and a category filter. Tap one -> Ingredient Information.
class IngredientListScreen extends StatefulWidget {
  const IngredientListScreen({super.key});

  @override
  State<IngredientListScreen> createState() => _IngredientListScreenState();
}

class _IngredientListScreenState extends State<IngredientListScreen> {
  late Future<List<Ingredient>> _all;
  String _search = '';
  String? _category;

  @override
  void initState() {
    super.initState();
    _all = HealthCookApi.instance.ingredients();
  }

  List<Ingredient> _filter(List<Ingredient> all) {
    final q = _search.trim().toLowerCase();
    return all
        .where((i) =>
            (q.isEmpty || i.name.toLowerCase().contains(q) || i.description.toLowerCase().contains(q)) &&
            (_category == null || i.category == _category))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: FutureBuilder<List<Ingredient>>(
            future: _all,
            builder: (context, snap) {
              final header = <Widget>[
                const Align(alignment: Alignment.centerLeft, child: BackLink(label: 'Back to Recipe Library')),
                const SizedBox(height: 8),
                Text('All Ingredients',
                    style: TextStyle(fontSize: wide ? 28 : 22, fontWeight: FontWeight.w700, color: kTextDark)),
                Text('What each ingredient is, its nutrition per 100 g, and the recipes that use it.',
                    style: TextStyle(fontSize: 12, color: kTextGrey)),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search ingredients (e.g. ampalaya, gata, patis)',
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
              ];
              if (snap.hasError) {
                return PageList(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  ...header,
                  ErrorView(
                      message: snap.error.toString(),
                      onRetry: () => setState(() => _all = HealthCookApi.instance.ingredients())),
                ]);
              }
              if (!snap.hasData) {
                return PageList(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [...header, const LoadingView()]);
              }
              final all = snap.data!;
              final categories = {for (final i in all) i.category}.toList()
                ..sort((a, b) => Ingredient.categoryLabel(a).compareTo(Ingredient.categoryLabel(b)));
              final shown = _filter(all);
              return PageList(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  ...header,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _CategoryChip(
                          label: 'All', selected: _category == null, onTap: () => setState(() => _category = null)),
                      for (final c in categories)
                        _CategoryChip(
                          label: Ingredient.categoryLabel(c),
                          selected: _category == c,
                          onTap: () => setState(() => _category = _category == c ? null : c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('${shown.length} ingredients', style: TextStyle(fontSize: 12, color: kTextDark)),
                  const SizedBox(height: 10),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text('No ingredient matches "$_search".', style: TextStyle(color: kTextGrey)),
                    ),
                  CardGrid(
                    phoneGap: 10,
                    spacing: 14,
                    minCardWidth: 300,
                    children: [for (final i in shown) _IngredientRow(ingredient: i)],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? kMint : kSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? kGreen : kFieldBorder),
          ),
          child: Text(label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? kGreenText : kTextDark)),
        ),
      ),
    );
  }
}

/// Picture, name, category, the start of the description, and "Contains ..." for allergens.
class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ingredient});
  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) {
    final i = ingredient;
    final radius = BorderRadius.circular(14);
    return Material(
      color: kSurface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => Navigator.pushNamed(context, Routes.ingredientDetail, arguments: i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: kFieldBorder)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: kTileGreen, shape: BoxShape.circle),
                child: ClipOval(child: AppImage(i.imagePath, fit: BoxFit.contain)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kTextDark)),
                    Text(Ingredient.categoryLabel(i.category), style: TextStyle(fontSize: 11, color: kHint)),
                    const SizedBox(height: 4),
                    Text(
                      i.description.isEmpty ? 'No description yet.' : i.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: kTextGrey, height: 1.3),
                    ),
                    if (i.allergens.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Contains ${i.allergens.map(allergenLabel).join(', ')}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kRed)),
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
