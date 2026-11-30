import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/responsive.dart';
import 'app_image.dart';

/// Figma web Login / Create Account: the food photo with "Cook Better. Eat Better. Live Better." on the
/// left half, the form ([child]) on the right half. On the phone only [child] is shown.
///
/// Picture: app/assets/images/login_photo.jpg (the salmon bowl from the Figma web Login).
class AuthSplit extends StatelessWidget {
  const AuthSplit({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isWide(context)) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const AppImage('assets/images/login_photo.jpg'),
              Container(color: const Color(0x4435C995)), // green tint over the photo
              Positioned(
                left: 40,
                right: 40,
                bottom: 48,
                child: Text(
                  '“Cook Better. Eat Better.\nLive Better.”',
                  style: TextStyle(
                    fontSize: 44,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 12)],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: ColoredBox(color: kBackground, child: child)),
      ],
    );
  }
}
