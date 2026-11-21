import 'package:flutter/material.dart';
import '../core/theme.dart';

enum PillStyle { black, outline, green, grey, red }

/// Rounded button used on the scanner, recipe and meal planner screens,
/// e.g. black "Start Cooking", outlined "Scan Another", green "Get Recipes".
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = PillStyle.black,
    this.height = 40,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final PillStyle style;
  final double height;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (style) {
      PillStyle.black => (Colors.black, Colors.white),
      PillStyle.outline => (Colors.white, kTextDark),
      PillStyle.green => (const Color(0xFF4CB560), Colors.white),
      PillStyle.grey => (const Color(0xFFE6E6E6), kTextDark),
      PillStyle.red => (kRed, Colors.white),
    };
    return SizedBox(
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: style == PillStyle.green
              ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              : StadiumBorder(
                  side: style == PillStyle.outline ? const BorderSide(color: kTextDark) : BorderSide.none,
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 6)],
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
