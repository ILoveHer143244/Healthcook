import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/back_link.dart';
import '../../widgets/disclaimer_banner.dart';

/// Figma food screen, e.g. "Oatmeal - Good for your Heart": why it helps and dishes to try.
/// Tap a dish to open its recipe.
/// Open it with: Navigator.pushNamed(context, Routes.wellnessFood, arguments: food)
/// or, to show where the user came from: arguments: (food: food, from: 'Kidney Disease')
class WellnessFoodScreen extends StatelessWidget {
  const WellnessFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final (food, from) = switch (ModalRoute.of(context)?.settings.arguments) {
      (food: WellnessFood f, from: String s) => (f, s),
      WellnessFood f => (f, null),
      _ => (DummyData.wellnessFoods[2], null),
    };

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: kPageGradient),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const AppLogo(),
              Align(alignment: Alignment.centerLeft, child: BackLink(label: from == null ? 'Back' : 'Back to $from')),
              const SizedBox(height: 10),
              Text(food.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              Text('Good for your ${food.goodFor}', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              Text('Why it helps', style: TextStyle(fontSize: 21, color: pick(const Color(0xFF3D8B2F), const Color(0xFF7CC46A)))),
              const SizedBox(height: 10),
              Text(food.whyItHelps, style: TextStyle(fontSize: 15, color: kTextGrey, height: 1.4)),
              const SizedBox(height: 24),
              Text('Also try these ${food.name} dishes', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 16),
              for (final dish in food.dishes) _DishTile(name: dish),
              const SizedBox(height: 16),
              const DisclaimerBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DishTile extends StatelessWidget {
  const _DishTile({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final recipe = DummyData.recipeNamed(name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: kSurface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: recipe == null ? null : () => Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: kHint),
            ),
            child: Row(children: [
              CircleAvatar(radius: 5, backgroundColor: kOrange),
              const SizedBox(width: 14),
              Expanded(child: Text(name, style: const TextStyle(fontSize: 18))),
            ]),
          ),
        ),
      ),
    );
  }
}
