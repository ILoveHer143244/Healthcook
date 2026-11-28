import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Yellow "Disclaimer" box. Show it on Home, the Wellness pages, and recipe warnings.
class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kDisclaimerBg,
        border: Border.all(color: kDisclaimerBorder, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text.rich(
        TextSpan(
          style: TextStyle(color: kDisclaimerText, fontSize: 14),
          children: const [
            TextSpan(text: 'Disclaimer: ', style: TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(
              text: 'This information is for general awareness only and cannot replace professional '
                  'medical advice. Please consult a doctor for diagnosis and treatment.',
            ),
          ],
        ),
      ),
    );
  }
}
