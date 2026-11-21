import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Green gradient pill button ("Log in", "Continue").
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.height = 44});

  final String label;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return Material(
      borderRadius: radius,
      child: Ink(
        height: height,
        decoration: BoxDecoration(gradient: kButtonGradient, borderRadius: radius),
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

/// White pill button with a grey border ("Back", "Google").
class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({super.key, required this.onPressed, required this.child, this.height = 40});

  final VoidCallback onPressed;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: kTextDark,
          side: const BorderSide(color: kFieldBorder),
          shape: const StadiumBorder(),
        ),
        child: child,
      ),
    );
  }
}
