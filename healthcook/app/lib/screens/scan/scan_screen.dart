import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/pill_button.dart';

/// Figma "Scanner": choose or take a photo of your ingredients.
///
/// For now both buttons skip the real camera and open the result with a sample photo.
/// Later: add the image_picker package, send the photo to POST /api/scan/detect,
/// then open the Detected Ingredients screen with the result.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void openResult() => Navigator.pushNamed(context, Routes.detectedIngredients);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageList(
          maxWidth: 900,
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
          children: [
            Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: const Color(0xFF4CC06A), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 30),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Scan Your Ingredients',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            DashedBorderBox(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, isWide(context) ? 56 : 32, 16, isWide(context) ? 64 : 40),
                child: Column(
                  children: [
                    Icon(Icons.upload_outlined, size: 30, color: kHint),
                    const SizedBox(height: 16),
                    const Text('Upload Ingredients Image', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Take a photo or upload an image of your Ingredients',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: kTextGrey)),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        PillButton(
                          label: 'Choose File',
                          icon: Icons.upload_outlined,
                          height: 34,
                          onPressed: openResult,
                        ),
                        PillButton(
                          label: 'Take Photo',
                          icon: Icons.camera_alt_outlined,
                          style: PillStyle.outline,
                          height: 34,
                          onPressed: openResult,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
