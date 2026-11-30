import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/back_link.dart';
import '../../widgets/disclaimer_banner.dart';
import 'wellness_widgets.dart';

/// Figma "Wellness Tab" for a health risk, e.g. High Blood Pressure:
/// what it is and the recommended foods. Tap a food -> food screen.
/// Open it with: Navigator.pushNamed(context, Routes.conditionDetail, arguments: risk)
class ConditionDetailScreen extends StatelessWidget {
  const ConditionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const guide = DummyData.diabetes;
    final risk = ModalRoute.of(context)?.settings.arguments as HealthRisk? ?? guide.risks.first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          maxWidth: 960,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            if (!isWide(context)) const AppLogo(), // the web sidebar already shows it
            const Align(alignment: Alignment.centerLeft, child: BackLink(label: 'Back')),
            const SizedBox(height: 4),
            Text(risk.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            Text('${guide.name} health risk', style: TextStyle(fontSize: 13, color: kTextGrey)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kHint),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.error_outline, color: Color(0xFF2E9E4F), size: 20),
                    SizedBox(width: 6),
                    Text('What is it?', style: TextStyle(fontSize: 15)),
                  ]),
                  const SizedBox(height: 6),
                  Text(risk.whatIsIt, style: const TextStyle(fontSize: 15, height: 1.3)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recommended Fruits and Foods',
                        style: TextStyle(fontSize: 16, color: pick(const Color(0xFF2E7D32), const Color(0xFF8FD694)))),
                    Text('Tap the food to see recipes and benefits for ${guide.name.toLowerCase()}',
                        style: TextStyle(fontSize: 11, color: kTextGrey)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 14),
            FoodChipGrid(foods: risk.recommendedFoods, from: risk.title),
            const SizedBox(height: 16),
            const DisclaimerBanner(),
          ],
        ),
      ),
    );
  }
}
