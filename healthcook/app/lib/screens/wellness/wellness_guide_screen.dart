import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/wellness.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_image.dart';
import 'wellness_widgets.dart';

/// Figma "Wellness Guide - Body Organs Connection": organs linked to the user's condition
/// and the health categories. Tap a category -> category screen. "Learn more" -> organ screen.
class WellnessGuideScreen extends StatelessWidget {
  const WellnessGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Later: the user's saved condition from their profile.
    const guide = DummyData.diabetes;

    final wide = isWide(context); // web: the four organs in one row
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
          children: [
            Text('${guide.name} Wellness Guide',
                style: TextStyle(fontSize: wide ? 28 : 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(guide.guideSubtitle, style: TextStyle(fontSize: 15, color: kTextGrey)),
            const SizedBox(height: 18),
            Text('My Body & ${guide.name}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: wide ? 4 : 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.85,
                mainAxisExtent: wide ? 210 : null, // web: same height at any window width
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (int i = 0; i < guide.organs.length; i++) _OrganCard(number: i + 1, organ: guide.organs[i]),
              ],
            ),
            const SizedBox(height: 20),
            ConditionProfileBanner(condition: guide.name),
            const SizedBox(height: 24),
            const Text('Health categories', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            for (final c in guide.categories) _CategoryCard(category: c),
          ],
        ),
      ),
    );
  }
}

class _OrganCard extends StatelessWidget {
  const _OrganCard({required this.number, required this.organ});
  final int number;
  final Organ organ;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kHint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 70,
              height: 70,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: kTileGreen, borderRadius: BorderRadius.circular(14)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AppImage(organ.imagePath, fit: BoxFit.contain),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('$number. ${organ.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Expanded(
            child:
                Text(organ.description, overflow: TextOverflow.fade, style: TextStyle(fontSize: 11, color: kTextDark)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () => Navigator.pushNamed(context, Routes.organDetail, arguments: organ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('Learn more  >', style: TextStyle(fontSize: 11, color: kOrange)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});
  final HealthCategory category;

  @override
  Widget build(BuildContext context) {
    final dishes = DummyData.recipesNamed(category.recipeNames).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Material(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(context, Routes.healthCategory, arguments: category),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kTextDark),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      Text(category.description, style: TextStyle(fontSize: 11, color: kTextGrey)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: kLime, borderRadius: BorderRadius.circular(8)),
                  child: Text('$dishes dishes',
                      style: TextStyle(fontSize: 11, color: pick(const Color(0xFF2E7D32), const Color(0xFFCDEB9C)))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
