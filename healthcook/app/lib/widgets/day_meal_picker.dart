import 'package:flutter/material.dart';
import '../core/app_colors.dart';

const List<String> _days = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];
const List<String> _meals = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

/// Pop-up in the middle of the screen used by "Add to meal plan" (phone and website).
/// Returns { 'dayOfWeek': 0-6, 'mealType': 'breakfast' | ... } or null if closed.
Future<Map<String, Object>?> showDayMealPicker(BuildContext context) {
  int day = DateTime.now().weekday - 1; // starts on today, like the Meal Planner
  String meal = _meals.first;

  return showDialog<Map<String, Object>>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: kSurface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: StatefulBuilder(
          builder: (ctx, setState) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Add to meal plan',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextDark)),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                Text('Day', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kTextGrey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (int i = 0; i < _days.length; i++)
                      ChoiceChip(
                        label: Text(_days[i]),
                        selected: day == i,
                        onSelected: (_) => setState(() => day = i),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Meal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kTextGrey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final m in _meals)
                      ChoiceChip(
                        label: Text(m),
                        selected: meal == m,
                        onSelected: (_) => setState(() => meal = m),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx, <String, Object>{
                      'dayOfWeek': day,
                      'mealType': meal.toLowerCase(),
                    }),
                    child: const Text('Add'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
