import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/nutrition.dart';

/// The "Nutrition per 100g" table: name, amount and % Daily Value, with grey stripes.
class NutritionTable extends StatelessWidget {
  const NutritionTable({super.key, required this.nutrition, this.title = 'Nutrition per 100g'});

  final Nutrition nutrition;
  final String title;

  @override
  Widget build(BuildContext context) {
    final rows = nutrition.rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark)),
        const SizedBox(height: 10),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: kMintBorder),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++)
                Container(
                  color: i.isOdd ? pick(const Color(0xFFE8E8E8), const Color(0xFF2A2A2A)) : kSurface,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(flex: 5, child: Text(rows[i].name)),
                      Expanded(flex: 4, child: Text(rows[i].amount)),
                      Text('${rows[i].dailyPercent}%'),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text('Percent Daily Values based on a 2,000 calories diet.',
            style: TextStyle(fontSize: 13, color: kHint)),
      ],
    );
  }
}
