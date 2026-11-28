import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/ingredient.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/nutrition_table.dart';
import '../../widgets/tag_chip.dart';

/// Figma "Ingredients Information after click".
/// Open it with: Navigator.pushNamed(context, Routes.ingredientDetail, arguments: ingredient)
class IngredientDetailScreen extends StatelessWidget {
  const IngredientDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ingredient =
        ModalRoute.of(context)?.settings.arguments as Ingredient? ?? DummyData.ingredients.first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackLink()),
            Center(
              child: Container(
                width: 110,
                height: 110,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: Color(0xFF4ED6A8), shape: BoxShape.circle),
                child: ClipOval(child: AppImage(ingredient.imagePath, fit: BoxFit.contain)),
              ),
            ),
            const SizedBox(height: 12),
            Text(ingredient.name,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [for (final t in ingredient.tags) TagChip(t, color: const Color(0xFF4ED6A8), fontSize: 10)],
            ),
            const SizedBox(height: 20),
            _GuideCard(ingredient: ingredient),
            if (ingredient.benefits.isNotEmpty) ...[
              const SizedBox(height: 24),
              _BenefitsBox(benefits: ingredient.benefits),
            ],
            const SizedBox(height: 28),
            NutritionTable(nutrition: ingredient.per100g),
          ],
        ),
      ),
    );
  }
}

/// "Spring Onion Guide & Wellness Tips" card with "see more", Storage Tip and Diabetic Tip.
class _GuideCard extends StatefulWidget {
  const _GuideCard({required this.ingredient});
  final Ingredient ingredient;

  @override
  State<_GuideCard> createState() => _GuideCardState();
}

class _GuideCardState extends State<_GuideCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final i = widget.ingredient;
    final isLong = i.guide.length > 180;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: kMintBorder),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${i.name} Guide & Wellness Tips', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (i.guide.isNotEmpty)
            Text(
              i.guide,
              maxLines: _expanded || !isLong ? null : 5,
              overflow: _expanded || !isLong ? null : TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, height: 1.3),
            ),
          if (isLong)
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'see less' : 'see more',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          if (i.storageTip != null) _tip(Icons.donut_large, const Color(0xFF3DAA4F), 'Storage Tip:', i.storageTip!),
          if (i.diabeticTip != null)
            _tip(Icons.lightbulb_outline, const Color(0xFFE9B949), 'Diabetic Tip:', i.diabeticTip!),
        ],
      ),
    );
  }

  Widget _tip(IconData icon, Color color, String title, String text) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 3), child: Icon(icon, size: 16, color: color)),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: text),
                ]),
                style: const TextStyle(fontSize: 16, height: 1.3),
              ),
            ),
          ],
        ),
      );
}

/// Green "Essential Health Benefits" box.
class _BenefitsBox extends StatelessWidget {
  const _BenefitsBox({required this.benefits});
  final List<HealthBenefit> benefits;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      decoration: BoxDecoration(color: kMintBox, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.spa, color: Color(0xFF2E9E4F)),
              SizedBox(width: 8),
              Flexible(
                child: Text('Essential Health Benefits', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          for (final b in benefits)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.eco, size: 20, color: Color(0xFF2E9E4F)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${b.title}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: b.text),
                      ]),
                      style: const TextStyle(fontSize: 16, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
