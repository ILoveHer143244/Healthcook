import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_split.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/selection_card.dart';

/// What the user picks on the three onboarding screens. Kept here while they move between the screens;
/// the Diet Preference screen saves all three to the backend at the end (PUT /api/profile/health).
abstract final class SignUpChoices {
  static final Set<String> conditions = {};
  static final Set<String> allergies = {};
  static final Set<String> preferences = {};

  static void clear() {
    conditions.clear();
    allergies.clear();
    preferences.clear();
  }
}

/// Shared layout of the onboarding screens (Health Conditions, Allergies and Diet Preference):
/// logo, "Create your account", the selection card, Back / Continue, and "Sign in".
class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.subtitle,
    required this.caption,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.onSkip,
    required this.onBack,
    required this.onContinue,
  });

  final String subtitle;
  final String caption;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onSkip;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthSplit(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppLogo(),
                    const SizedBox(height: 32),
                    Text(
                      'Create your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: kTextGrey),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextDark),
                    ),
                    const SizedBox(height: 20),
                    SelectionCard(
                      caption: caption,
                      options: options,
                      selected: selected,
                      onToggle: onToggle,
                      onSkip: onSkip,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinePillButton(
                            onPressed: onBack,
                            child: const Text('Back', style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(width: 50),
                        Expanded(child: PrimaryButton(label: 'Continue', onPressed: onContinue, height: 40)),
                      ],
                    ),
                    const SizedBox(height: 80),
                    const SignInPrompt(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
