import 'package:flutter/material.dart';
import '../../core/routes.dart';
import 'onboarding_layout.dart';

/// Figma "Health condition" screen.
/// The "< 1 2 >" pager shows more conditions on the same screen.
/// Only Continue or Skip opens the Allergies screen.
class OnboardingConditionsScreen extends StatefulWidget {
  const OnboardingConditionsScreen({super.key});

  @override
  State<OnboardingConditionsScreen> createState() => _OnboardingConditionsScreenState();
}

class _OnboardingConditionsScreenState extends State<OnboardingConditionsScreen> {
  /// 6 per page. Page 1 is from Figma. Page 2 is a placeholder: change it to your final list.
  static const _conditions = [
    // Page 1
    'Diabetes',
    'Hypertension',
    'High cholesterol',
    'Kidney disease',
    'Obesity',
    'Heart disease',
    // Page 2
    'Fatty liver',
    'Gout',
    'Asthma',
    'Anemia',
    'Stroke',
    'None',
  ];
  Set<String> get _selected => SignUpChoices.conditions; // kept while moving between the screens

  void _next() => Navigator.pushNamed(context, Routes.onboardingAllergies);

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      subtitle: 'Health Conditions',
      caption: 'Select your health condition',
      options: _conditions,
      selected: _selected,
      onToggle: (c) => setState(() => _selected.contains(c) ? _selected.remove(c) : _selected.add(c)),
      onSkip: () {
        _selected.clear(); // Skip = no choice on this step
        _next();
      },
      onBack: () => Navigator.pop(context),
      onContinue: _next,
    );
  }
}
