import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/recipe.dart';
import '../../services/healthcook_api.dart';
import '../../services/meal_plan_store.dart';
import '../../services/session.dart';
import '../../widgets/app_image.dart';
import '../../widgets/load_state.dart';
import '../../widgets/pill_button.dart';

/// Figma "Meal planner M": pick a date, see that day's breakfast, lunch, dinner and snack,
/// add or remove meals, and see the day's totals.
/// Website (Figma "Meal Planner"): the whole week in a table, meals down the side, Monday to Sunday across,
/// and the Daily Totals in the last row. Pick a date to see another week.
/// The plan is saved in the backend (MealPlanStore -> /api/meal-plans). Auto-Generate uses the backend's
/// meal planner rules: only recipes that suit this user.
class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  final _store = MealPlanStore.instance;
  DateTime _date = DateTime.now();
  int _loadedFor = -1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadedFor = Session.instance.healthVersion;
    _store.load(_date);
    Session.instance.addListener(_onSession);
  }

  @override
  void dispose() {
    Session.instance.removeListener(_onSession);
    super.dispose();
  }

  /// New health profile -> the warnings may change.
  void _onSession() {
    if (Session.instance.healthVersion == _loadedFor) return;
    _loadedFor = Session.instance.healthVersion;
    _store.load(_date, force: true);
  }

  /// Runs a change, shows the backend's error if it fails.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showMessage(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// 0 = Monday ... 6 = Sunday
  int get _day => _date.weekday - 1;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _date = picked);
      _store.load(picked); // another week loads from the backend
    }
  }

  /// A pop-up in the middle of the screen listing the recipes that suit this user (from the backend) to pick one.
  /// [day]: 0 = Monday ... 6 = Sunday; null = the picked date.
  Future<void> _addMeal(String mealType, {int? day}) async {
    final options = HealthCookApi.instance.recipes().then((all) => all.where((r) => !r.isFlagged).toList());
    final recipe = await showDialog<Recipe>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: kSurface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 480, maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Add ${_label(mealType)}',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextDark)),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Only recipes that suit your health profile are listed.',
                    style: TextStyle(fontSize: 12, color: kTextGrey)),
              ),
              const Divider(height: 1),
              Flexible(
                child: FutureBuilder<List<Recipe>>(
                  future: options,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return Padding(padding: const EdgeInsets.all(20), child: Text(snap.error.toString()));
                    }
                    if (!snap.hasData) return const LoadingView(padding: 24);
                    final recipes = snap.data!;
                    if (recipes.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('No recipes to add yet.', style: TextStyle(color: kTextGrey)),
                      );
                    }
                    return ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      children: [
                        for (final r in recipes)
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(width: 44, height: 44, child: AppImage(r.imagePath, fit: BoxFit.cover)),
                            ),
                            title: Text(r.name, style: TextStyle(fontWeight: FontWeight.w600, color: kTextDark)),
                            subtitle: Text('${r.calories} cal', style: TextStyle(color: kTextGrey)),
                            trailing: Icon(Icons.add_circle_outline, color: kGreen),
                            onTap: () => Navigator.pop(context, r),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (recipe != null) await _run(() => _store.set(day ?? _day, mealType, recipe));
  }

  Future<void> _autoGenerate() => _run(() async {
        final plan = await _store.autoGenerate();
        if (!mounted) return;
        final left = plan.excluded.length;
        showMessage(
          context,
          plan.added == 0
              ? 'Your week is already full.'
              : 'Added ${plan.added} meals.${switch (left) {
                  0 => '',
                  1 => ' 1 recipe was left out because it may not suit you.',
                  _ => ' $left recipes were left out because they may not suit you.',
                }}',
        );
      });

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
            if (_store.error != null) {
              return ListView(children: [
                const SizedBox(height: 60),
                ErrorView(message: _store.error!, onRetry: () => _store.load(_date, force: true)),
              ]);
            }
            final meals = _store.recipesFor(_day);
            double sum(double Function(Recipe r) f) => meals.fold(0, (total, r) => total + f(r));
            final calories = sum((r) => r.calories.toDouble()).round();
            final wide = isWide(context);

            return PageList(
              maxWidth: 1300,
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
              children: [
                Text(wide ? 'Meal Planner' : 'Weekly Meal Planner',
                    style: TextStyle(fontSize: wide ? 28 : 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Plan your healthy meals for the week ahead', style: TextStyle(fontSize: 14, color: kTextGrey)),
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
                          Text(wide ? 'Week of ${_mondayText()}' : dateText, style: const TextStyle(fontSize: 13)),
                          const SizedBox(width: 10),
                          const Icon(Icons.calendar_month_outlined, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (_store.loading || _busy) LinearProgressIndicator(color: kGreen, minHeight: 2),
                if (wide)
                  _WeekTable(
                    today: _todayInWeek(),
                    recipeFor: _store.recipeFor,
                    recipesFor: _store.recipesFor,
                    onOpen: (r) => Navigator.pushNamed(context, Routes.recipeDetail, arguments: r),
                    onAdd: (day, mealType) => _addMeal(mealType, day: day),
                    onRemove: (day, mealType) => _run(() => _store.remove(day, mealType)),
                  )
                else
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
                        Divider(color: kTextDark, thickness: 2, height: 24),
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

  /// "30/11/2026": the Monday of the picked week.
  String _mondayText() {
    final m = DateTime(_date.year, _date.month, _date.day - _day);
    return '${m.day.toString().padLeft(2, '0')}/${m.month.toString().padLeft(2, '0')}/${m.year}';
  }

  /// Today's column (0-6) when the picked week is this week, else null.
  int? _todayInWeek() {
    final now = DateTime.now();
    final monday = DateTime(_date.year, _date.month, _date.day - _day);
    final days = DateTime(now.year, now.month, now.day).difference(monday).inDays;
    return days >= 0 && days < 7 ? days : null;
  }

  Widget _mealSlot(String mealType) {
    final recipe = _store.recipeFor(_day, mealType);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recipe != null) ...[
            Text(_label(mealType), style: TextStyle(fontSize: 12, color: kTextGrey)),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: pick(const Color(0xFFE6E6E6), const Color(0xFF2A2A2A)),
                    borderRadius: BorderRadius.circular(8)),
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
                          Text('${recipe.calories} cal', style: TextStyle(fontSize: 11, color: kHint)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      onPressed: () => _run(() => _store.remove(_day, mealType)),
                      icon: Icon(Icons.delete_outline, color: kRed),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Text(_label(mealType), style: TextStyle(fontSize: 12, color: kTextGrey)),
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
                  side: BorderSide(color: kTextDark),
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

/// Website week table (Figma "Meal Planner"): a row per meal, a column per day, Daily Totals at the bottom.
/// An empty box has a "+" to add a meal; a filled one shows the recipe, its calories and a delete button.
class _WeekTable extends StatelessWidget {
  const _WeekTable({
    required this.today,
    required this.recipeFor,
    required this.recipesFor,
    required this.onOpen,
    required this.onAdd,
    required this.onRemove,
  });

  final int? today;
  final Recipe? Function(int day, String mealType) recipeFor;
  final List<Recipe> Function(int day) recipesFor;
  final ValueChanged<Recipe> onOpen;
  final void Function(int day, String mealType) onAdd;
  final void Function(int day, String mealType) onRemove;

  static const _shortWidth = 900.0; // below this the table scrolls sideways

  static String _label(String mealType) => mealType[0].toUpperCase() + mealType.substring(1);

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget child) => Padding(padding: const EdgeInsets.all(5), child: child);
    Widget rowLabel(String text) => Padding(
          padding: const EdgeInsets.only(left: 6, right: 4),
          child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        );

    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {0: FixedColumnWidth(100)},
      children: [
        TableRow(children: [
          cell(rowLabel('Meal')),
          for (int d = 0; d < 7; d++)
            cell(Text(
              MealPlanStore.dayNames[d],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: d == today ? kGreenText : kTextDark,
              ),
            )),
        ]),
        for (final m in MealPlanStore.mealTypes)
          TableRow(children: [
            cell(rowLabel(_label(m))),
            for (int d = 0; d < 7; d++) cell(_slot(context, d, m)),
          ]),
        TableRow(children: [
          cell(rowLabel('Daily Totals')),
          for (int d = 0; d < 7; d++) cell(_totals(recipesFor(d))),
        ]),
      ],
    );

    return LayoutBuilder(builder: (context, constraints) {
      final box = Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kTextGrey),
        ),
        child: table,
      );
      if (constraints.maxWidth >= _shortWidth) return box;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: _shortWidth, child: box),
      );
    });
  }

  Widget _slot(BuildContext context, int day, String mealType) {
    final recipe = recipeFor(day, mealType);
    final radius = BorderRadius.circular(10);
    if (recipe == null) {
      return SizedBox(
        height: 96,
        child: Tooltip(
          message: 'Add ${_label(mealType)}',
          child: Material(
            color: kSurface,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: () => onAdd(day, mealType),
              child: Container(
                decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: kFieldBorder)),
                alignment: Alignment.center,
                child: Icon(Icons.add, size: 26, color: kTextGrey),
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: 96,
      child: Material(
        color: kSurface,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => onOpen(recipe),
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 2, 6),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: recipe.isFlagged ? kRedSoft : kFieldBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2)),
                    ),
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: IconButton(
                        tooltip: 'Remove',
                        padding: EdgeInsets.zero,
                        iconSize: 17,
                        onPressed: () => onRemove(day, mealType),
                        icon: Icon(Icons.delete_outline, color: kRed),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: kTagGreen, borderRadius: BorderRadius.circular(8)),
                  child: Text('${recipe.calories} cal',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
                const SizedBox(height: 2),
                Text(recipe.timeLabel, style: TextStyle(fontSize: 10, color: kHint)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _totals(List<Recipe> meals) {
    final radius = BorderRadius.circular(10);
    if (meals.isEmpty) {
      return Container(
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: kStepInactive)),
        child: Text('No meals', style: TextStyle(fontSize: 11, color: kHint)),
      );
    }
    int sum(double Function(Recipe r) f) => meals.fold<double>(0, (t, r) => t + f(r)).round();
    return Container(
      height: 80,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: kMint.withValues(alpha: 0.45),
        borderRadius: radius,
        border: Border.all(color: kMintBorder),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${sum((r) => r.calories.toDouble())} cal',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            Text('P: ${sum((r) => r.protein)}g', style: TextStyle(fontSize: 10, color: kTextGrey)),
            Text('C: ${sum((r) => r.carbs)}g', style: TextStyle(fontSize: 10, color: kTextGrey)),
            Text('F: ${sum((r) => r.fat)}g', style: TextStyle(fontSize: 10, color: kTextGrey)),
          ],
        ),
      ),
    );
  }
}
