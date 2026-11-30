import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';

/// Pieces shared by the Wellness screens.

/// Mint "Diabetes Profile: Tips and categories are personalized for your condition" banner.
class ConditionProfileBanner extends StatelessWidget {
  const ConditionProfileBanner({super.key, required this.condition});
  final String condition;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: kMintBorder),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(Icons.medical_services_outlined, color: kGreenText, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$condition Profile: ', style: const TextStyle(fontWeight: FontWeight.w600)),
                const TextSpan(text: 'Tips and categories are personalized for your condition'),
              ]),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Red list of related health risks. Tap one to open the risk screen.
class HealthRiskList extends StatelessWidget {
  const HealthRiskList({super.key, required this.guide});
  final ConditionGuide guide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.error_outline, color: kRed, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child:
                Text('Common health risks (${guide.name}-Related Complication)', style: const TextStyle(fontSize: 14)),
          ),
        ]),
        const SizedBox(height: 10),
        Text('Tap a Condition to learn more.', style: TextStyle(fontSize: 13, color: kTextGrey)),
        const SizedBox(height: 10),
        for (final risk in guide.risks)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Material(
              color: kSurface,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.pushNamed(context, Routes.conditionDetail, arguments: risk),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kMintBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: '•  ${risk.title} (${risk.medicalName}): ',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: risk.summary),
                          ]),
                          style: TextStyle(fontSize: 13, color: kRed),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: kRed, size: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Healthy Practices for Diabetes" list.
class HealthyPracticesList extends StatelessWidget {
  const HealthyPracticesList({super.key, required this.guide});
  final ConditionGuide guide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.check_circle_outline, color: Color(0xFF2E9E4F), size: 24),
          const SizedBox(width: 8),
          Expanded(child: Text('Healthy Practices for ${guide.name}', style: const TextStyle(fontSize: 17))),
        ]),
        const SizedBox(height: 14),
        for (final p in guide.practices)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kMintBorder),
            ),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '•  ${p.title}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: p.text),
              ]),
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B8A73)),
            ),
          ),
      ],
    );
  }
}

/// Light-green food chips, three per row, with "View All".
/// Tap a chip to open the food screen (e.g. Oatmeal).
class FoodChipGrid extends StatefulWidget {
  const FoodChipGrid({super.key, required this.foods, this.from, this.initialCount = 8});
  final List<String> foods;

  /// Name of the page the chips are on (e.g. "Kidney Disease"), for the food page's "Back to ..." link.
  final String? from;
  final int initialCount;

  @override
  State<FoodChipGrid> createState() => _FoodChipGridState();
}

class _FoodChipGridState extends State<FoodChipGrid> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final shown = _all ? widget.foods : widget.foods.take(widget.initialCount).toList();
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Web: chips as wide as their name (Figma). Phone: three per row.
            final wide = isWide(context);
            final width = (constraints.maxWidth - 2 * 14) / 3;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final name in shown)
                  SizedBox(
                    width: wide ? null : width,
                    height: 42,
                    child: Material(
                      color: kChipGreen,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          final food = DummyData.foodWithChip(name);
                          if (food != null) {
                            Navigator.pushNamed(context, Routes.wellnessFood,
                                arguments: widget.from == null ? food : (food: food, from: widget.from!));
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: wide ? 20 : 0),
                          child: Center(
                            widthFactor: wide ? 1 : null,
                            child: Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: wide ? 15 : 12, color: kChipGreenText),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (widget.foods.length > widget.initialCount)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? 'Show Less' : 'View All',
                  style: const TextStyle(color: Color(0xFF3DBE5A), fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }
}
