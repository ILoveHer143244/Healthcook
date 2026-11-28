import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Red banner for allergy warnings and "may not suit" flags on a recipe.
class WarningBanner extends StatelessWidget {
  final String message;
  const WarningBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pick(const Color(0xFFFDECEC), const Color(0xFF3A1F1F)),
        border: Border.all(color: const Color(0xFFE57373)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }
}
