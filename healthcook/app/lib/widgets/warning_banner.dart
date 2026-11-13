import 'package:flutter/material.dart';

/// Red banner for allergy warnings and "may not suit" flags on a recipe.
class WarningBanner extends StatelessWidget {
  final String message;
  const WarningBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        border: Border.all(color: const Color(0xFFE57373)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }
}
