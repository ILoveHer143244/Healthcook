import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../models/recipe.dart';
import '../../services/dummy_data.dart';
import '../../services/meal_plan_store.dart';
import '../../widgets/app_image.dart';
import '../../widgets/pill_button.dart';

/// Figma "Meal planner M": pick a date, see that day's breakfast, lunch, dinner and snack,
/// add or remove meals, and see the day's totals.
class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  final _store = MealPlanStore.instance;
  DateTime _date = DateTime.now();

  /// 0 = Monday ... 6 = Sunday
  int get _day => _date.weekday - 1;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _addMeal(String mealType) async {
    final options = DummyData.recipes.where((r) => !r.isFlagged).toList();
    final recipe = await showModalBottomSheet<Recipe>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Add ${_label(mealType)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            for (final r in options)
              ListTile(
                title: Text(r.name),
                subtitle: Text('${r.calories} cal'),
                onTap: () => Navigator.pop(context, r),
              ),
          ],
        ),
      ),
    );
    if (recipe != null) _store.set(_day, mealType, recipe);
  }

  void _autoGenerate() {
    _store.autoGenerate();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Meal plan created for the whole week.')));
  }

  static String _label(String mealType) => mealType[0].toUpperCase() + mealType.substring(1);

  @override
  Widget build(BuildContext context) {
    final d = _date;
    final dateText = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final meals = _store.recipesFor(_day);
            double sum(double Function(Recipe r) f) => meals.fold(0, (total, r) => total + f(r));
            final calories = sum((r) => r.calories.toDouble()).round();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
              children: [
                const Text('Weekly Meal Planner', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Plan your healthy meals for the week ahead', style: TextStyle(fontSize: 14, color: kTextGrey)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    PillButton(label: 'Auto-Generate Plan', height: 34, onPressed: _autoGenerate),
                    PillButton(
                      label: 'Shopping List',
                      style: PillStyle.outline,
                      height: 34,
                      onPressed: () => Navigator.pushNamed(context, Routes.shoppingList),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: kTextGrey),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(dateText, style: const TextStyle(fontSize: 13)),
                          const SizedBox(width: 10),
                          const Icon(Icons.calendar_month_outlined, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: kTextGrey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(MealPlanStore.dayNames[_day],
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
                        ),
                        Text('$calories cal', style: const TextStyle(fontSize: 15)),
                      ]),
                      for (final m in MealPlanStore.mealTypes) _mealSlot(m),
                      const Divider(color: kTextDark, thickness: 2, height: 24),
                      Row(
                        children: [
                          _total('Calories', '$calories'),
                          _total('Protein', '${sum((r) => r.protein).round()}g'),
                          _total('Carbs', '${sum((r) => r.carbs).round()}g'),
                          _total('Fat', '${sum((r) => r.fat).round()}g'),
                          _total('Sodium', '${sum((r) => r.sodium).round()}mg'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _mealSlot(String mealType) {
    final recipe = _store.recipeFor(_day, mealType);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recipe != null) ...[
            Text(_label(mealType), style: const TextStyle(fontSize: 12, color: kTextGrey)),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFE6E6E6), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: AppImage(recipe.imagePath, width: 54, height: 54),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(recipe.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          Text('${recipe.calories} cal', style: const TextStyle(fontSize: 11, color: kHint)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      onPressed: () => _store.remove(_day, mealType),
                      icon: const Icon(Icons.delete_outline, color: kRed),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Text(_label(mealType), style: const TextStyle(fontSize: 12, color: kTextGrey)),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 32,
              child: OutlinedButton.icon(
                onPressed: () => _addMeal(mealType),
                icon: const Icon(Icons.add, size: 18),
                label: Text('Add ${_label(mealType)}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kTextDark,
                  side: const BorderSide(color: kTextDark),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _total(String label, String value) => Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}
