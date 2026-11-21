import 'package:flutter/material.dart';

const List<String> _days = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];
const List<String> _meals = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

/// Bottom sheet used by "Add to meal plan".
/// Returns { 'dayOfWeek': 0-6, 'mealType': 'breakfast' | ... } or null if closed.
Future<Map<String, Object>?> showDayMealPicker(BuildContext context) {
  int day = DateTime.now().weekday - 1; // starts on today, like the Meal Planner
  String meal = _meals.first;

  return showModalBottomSheet<Map<String, Object>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add to meal plan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (int i = 0; i < _days.length; i++)
                  ChoiceChip(
                    label: Text(_days[i]),
                    selected: day == i,
                    onSelected: (_) => setState(() => day = i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final m in _meals)
                  ChoiceChip(
                    label: Text(m),
                    selected: meal == m,
                    onSelected: (_) => setState(() => meal = m),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, <String, Object>{
                'dayOfWeek': day,
                'mealType': meal.toLowerCase(),
              }),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    ),
  );
}
