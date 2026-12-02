import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../core/routes.dart';
import '../../services/session.dart';
import '../../widgets/app_image.dart';
import '../../widgets/app_logo.dart';

/// Figma web landing page ("Food Your Way"): the first page of the website, before logging in.
/// The phone app does not have it (it opens on Login).
///
/// The menu links, "Use App" and the pages behind them need an account, so they open Login.
/// Picture: app/assets/images/landing_chef.png (the woman cooking, with a transparent background).
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  static const _menu = ['Home', 'Recipe', 'Food Scanner', 'Meal planner', 'Wellness'];

  @override
  Widget build(BuildContext context) {
    // Logged in already (stay logged in): straight into the app.
    void login() => Session.instance.user != null
        ? Navigator.pushNamedAndRemoveUntil(context, Routes.shell, (_) => false)
        : Navigator.pushNamed(context, Routes.login);
    void signUp() => Navigator.pushNamed(context, Routes.register);
    final wide = isWide(context);

    final hero = Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text('Food Your Way',
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: TextStyle(fontSize: wide ? 72 : 44, fontWeight: FontWeight.w800, height: 1.05, color: kTextDark)),
        const SizedBox(height: 28),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            "The kitchen's a laboratory, and everything that happens there has to do with science.",
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4, color: kTextDark),
          ),
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: signUp,
          style: FilledButton.styleFrom(
            backgroundColor: kGreenDark,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          child: const Text('Sign Up'),
        ),
        const SizedBox(height: 24),
        // The Figma "4.8 rating in the AppStore and Google Play" is left out: the app is not in the stores yet.
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_outlined, size: 20, color: kGreenText),
            const SizedBox(width: 8),
            Flexible(
              child: Text('Filipino recipes checked against your health conditions and allergies',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kTextGrey)),
            ),
          ],
        ),
      ],
    );

    final picture = SizedBox(
      height: wide ? 460 : 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Green shape behind the picture.
          Positioned.fill(
            child: FractionallySizedBox(
              widthFactor: 0.9,
              heightFactor: 0.8,
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF4AAE8C),
                  borderRadius: BorderRadius.circular(240),
                ),
              ),
            ),
          ),
          const AppImage('assets/images/landing_chef.png', fit: BoxFit.contain),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.symmetric(horizontal: wide ? 56 : 20, vertical: 20),
              children: [
                // Top bar: logo, menu, Use App.
                Row(
                  children: [
                    const AppLogo(iconSize: 44),
                    if (wide)
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            for (final item in _menu)
                              TextButton(
                                onPressed: login,
                                style: TextButton.styleFrom(foregroundColor: kTextDark),
                                child: Text(item, style: const TextStyle(fontSize: 17)),
                              ),
                          ],
                        ),
                      )
                    else
                      const Spacer(),
                    FilledButton(
                      onPressed: login,
                      style: FilledButton.styleFrom(
                        backgroundColor: pick(Colors.black, kGreenDark),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                      child: const Text('Use App'),
                    ),
                  ],
                ),
                SizedBox(height: wide ? 60 : 32),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: hero),
                      const SizedBox(width: 32),
                      Expanded(child: picture),
                    ],
                  )
                else ...[
                  hero,
                  const SizedBox(height: 32),
                  picture,
                ],
                const SizedBox(height: 60),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, Routes.helpSupport),
                icon: const Icon(Icons.help_outline, size: 18),
                label: const Text('Support'),
                style: FilledButton.styleFrom(
                  backgroundColor: pick(Colors.black, const Color(0xFF333333)),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
