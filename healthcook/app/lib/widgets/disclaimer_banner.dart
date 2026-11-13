import 'package:flutter/material.dart';

/// Show on Home, Wellness pages, and recipe warnings.
class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBE6),
        border: Border.all(color: const Color(0xFFD9D26B)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'This information is for general awareness only and does not replace advice from your doctor or dietitian.',
      ),
    );
  }
}
