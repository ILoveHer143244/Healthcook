import 'package:flutter/material.dart';
import '../../core/routes.dart';
import 'onboarding_layout.dart';

/// Sign-up step between Health Conditions and Diet Preference.
/// Same layout as the Diet Preference screen. The "< 1 2 >" pager shows more allergies
/// on the same screen. Only Continue or Skip opens the Diet Preference screen.
class OnboardingAllergiesScreen extends StatefulWidget {
  const OnboardingAllergiesScreen({super.key});

  @override
  State<OnboardingAllergiesScreen> createState() => _OnboardingAllergiesScreenState();
}

class _OnboardingAllergiesScreenState extends State<OnboardingAllergiesScreen> {
  /// 6 per page. The common food allergens; change it to your final list.
  static const _allergies = [
    // Page 1
    'Shellfish',
    'Fish',
    'Peanuts',
    'Eggs',
    'Milk',
    'Soy',
    // Page 2
    'Wheat (Gluten)',
    'Tree nuts',
    'Sesame',
    'None',
  ];
  Set<String> get _selected => SignUpChoices.allergies; // kept while moving between the screens

  void _next() => Navigator.pushNamed(context, Routes.onboardingPreferences);

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      subtitle: 'Allergies',
      caption: 'Select your food allergies',
      options: _allergies,
      selected: _selected,
      onToggle: (a) => setState(() => _selected.contains(a) ? _selected.remove(a) : _selected.add(a)),
      onSkip: () {
        _selected.clear(); // Skip = no choice on this step
        _next();
      },
      onBack: () => Navigator.pop(context),
      onContinue: _next,
    );
  }
}
