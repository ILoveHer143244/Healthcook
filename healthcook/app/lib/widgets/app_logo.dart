import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// The HealthCook logo.
///
/// Put your logo picture (the "HC" icon only, without the words) at:
///   app/assets/images/logo.png
/// Until the file exists, a grey placeholder box is shown instead.
///
/// [vertical] = true: big icon with "HEALTH COOK" under it (Login screen).
/// [vertical] = false: small icon with "HEALTH COOK" beside it (Sign-up screens).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.vertical = false});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final iconSize = vertical ? 150.0 : 60.0;
    final icon = Image.asset(
      'assets/images/logo.png',
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Container(
        width: iconSize,
        height: iconSize,
        color: kStepInactive,
        alignment: Alignment.center,
        child: const Text('logo.png', style: TextStyle(fontSize: 10)),
      ),
    );
    final name = Text(
      'HEALTH COOK',
      style: TextStyle(
        fontFamily: kBrandFont,
        fontSize: vertical ? 18 : 20,
        fontWeight: FontWeight.bold,
        color: pick(Colors.black, kTextDark),
      ),
    );

    if (vertical) {
      return Column(mainAxisSize: MainAxisSize.min, children: [icon, const SizedBox(height: 8), name]);
    }
    return Row(children: [icon, const SizedBox(width: 6), name]);
  }
}
