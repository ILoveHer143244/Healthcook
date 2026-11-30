import 'package:flutter/material.dart';
import '../../core/app_shell.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/detection.dart';
import '../../services/dummy_data.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/pill_button.dart';

/// Below this confidence the dot and percentage turn orange.
const kHighConfidence = 0.96;

/// Figma "After Ingredient Scan": the photo with the detected ingredients, Rescan / Get Recipes,
/// and a card for each ingredient with its confidence.
class DetectedIngredientsScreen extends StatelessWidget {
  const DetectedIngredientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Later: the detections returned by POST /api/scan/detect.
    const detections = DummyData.detections;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          maxWidth: 900,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackLink()),
            const ScanTitle('Ingredient Scanner'),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AppImage('assets/images/scan_sample.jpg',
                      height: isWide(context) ? 360 : 240, width: double.infinity),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20, horizontal: isWide(context) ? 80 : 20),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kFieldBorder),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.check_circle, color: Color(0xFF2E9E4F), size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text('${detections.length} Ingredients detected',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          const DetectionChipGrid(detections: detections),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: 'Rescan',
                    icon: Icons.close,
                    style: PillStyle.outline,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: PillButton(
                    label: 'Get Recipes',
                    style: PillStyle.green,
                    onPressed: () => Navigator.pushNamed(context, Routes.recipeMatches, arguments: detections),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Ingredient Scanner', style: TextStyle(fontSize: 15, color: kTextDark)),
            const SizedBox(height: 10),
            for (final d in detections) _DetectionCard(detection: d),
          ],
        ),
      ),
    );
  }
}

/// "Ingredient Scanner" / "Ingredient Recipes" title with "AI powered food Recognition".
class ScanTitle extends StatelessWidget {
  const ScanTitle(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        Text('AI powered food Recognition', style: TextStyle(fontSize: 12, color: kTextGrey)),
      ],
    );
  }
}

/// Two-column grid of grey chips: dot, name, confidence %.
class DetectionChipGrid extends StatelessWidget {
  const DetectionChipGrid({super.key, required this.detections});
  final List<Detection> detections;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final chipWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            for (final d in detections)
              Container(
                width: chipWidth,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: pick(const Color(0xFFEDEDED), const Color(0xFF2A2A2A)),
                    borderRadius: BorderRadius.circular(6)),
                child: Row(children: [
                  CircleAvatar(
                    radius: 4,
                    backgroundColor: d.confidence >= kHighConfidence ? const Color(0xFF4CAF50) : Colors.orange,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(d.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                  ),
                  Text('${(d.confidence * 100).round()}%', style: TextStyle(fontSize: 9, color: kTextGrey)),
                ]),
              ),
          ],
        );
      },
    );
  }
}

/// "Add Meal Planner" and "Scan Another" buttons at the bottom of the Get Recipes screen.
/// (After Ingredient Scan doesn't need them: it has Rescan at the top.)
class ScanActions extends StatelessWidget {
  const ScanActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PillButton(
            label: 'Add Meal Planner',
            icon: Icons.upload_outlined,
            onPressed: () => AppShell.goToTab(context, AppTab.mealPlan),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: PillButton(
            label: 'Scan Another',
            icon: Icons.camera_alt_outlined,
            style: PillStyle.outline,
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ),
      ],
    );
  }
}

/// One detected ingredient: picture, name, kcal and protein per 100 g, confidence.
/// Tap it to open the Ingredient Information screen.
class _DetectionCard extends StatelessWidget {
  const _DetectionCard({required this.detection});
  final Detection detection;

  @override
  Widget build(BuildContext context) {
    final ingredient = DummyData.ingredientNamed(detection.name);
    final n = ingredient?.per100g;
    final sure = detection.confidence >= kHighConfidence;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: kSurface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: ingredient == null
              ? null
              : () => Navigator.pushNamed(context, Routes.ingredientDetail, arguments: ingredient),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kTextGrey, width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kTextGrey)),
                  clipBehavior: Clip.antiAlias,
                  child: ingredient == null
                      ? const Icon(Icons.restaurant, size: 18)
                      : AppImage(ingredient.imagePath, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(detection.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      if (n != null)
                        Text('${n.calories.round()} kcal · ${n.protein}g protein per 100g',
                            style: TextStyle(fontSize: 11, color: kTextGrey)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text('${(detection.confidence * 100).round()}%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: sure ? const Color(0xFF2E9E4F) : const Color(0xFFB5A200),
                        )),
                    Text('Confidence', style: TextStyle(fontSize: 8, color: kTextGrey)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
