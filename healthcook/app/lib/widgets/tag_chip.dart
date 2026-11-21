import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Small rounded tag, e.g. "High Protein" (green) or "High Cholesterol" (red).
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.color = kTagGreen, this.textColor = Colors.white, this.fontSize = 11});

  /// A red warning tag.
  const TagChip.warning(this.label, {super.key, this.fontSize = 11})
      : color = kRed,
        textColor = Colors.white;

  final String label;
  final Color color;
  final Color textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: textColor, fontSize: fontSize, fontWeight: FontWeight.w600)),
    );
  }
}

/// Grey translucent badge on top of a recipe photo, e.g. "20 minutes".
class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.label, {super.key, this.color = const Color(0x99555555), this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 11, color: Colors.white), const SizedBox(width: 3)],
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
