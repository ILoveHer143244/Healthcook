import 'package:flutter/material.dart';
import '../../core/routes.dart';
import 'onboarding_layout.dart';

/// Figma "Health goal" / Diet Preference screen.
/// The "< 1 2 >" pager shows more preferences on the same screen.
/// Continue or Skip finishes sign-up and opens the app. Back returns to Allergies.
class OnboardingPreferencesScreen extends StatefulWidget {
  const OnboardingPreferencesScreen({super.key});

  @override
  State<OnboardingPreferencesScreen> createState() => _OnboardingPreferencesScreenState();
}

class _OnboardingPreferencesScreenState extends State<OnboardingPreferencesScreen> {
  /// 6 per page. Page 1 is from Figma. Page 2 is a placeholder: change it to your final list.
  static const _preferences = [
    // Page 1
    'Lacto Vegetarian',
    'Ovo Vegetarian',
    'Low Carb',
    'Pescatarian',
    'Vegan',
    'Vegetarian',
    // Page 2
    'Gluten Free',
    'Dairy Free',
    'Halal',
    'Low Fat',
    'Low Sodium',
    'None',
  ];
  final Set<String> _selected = {};

  void _finish() => Navigator.pushNamedAndRemoveUntil(context, Routes.shell, (_) => false);

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      subtitle: 'Diet Preference',
      caption: 'Select your diet preference',
      options: _preferences,
      selected: _selected,
      onToggle: (p) => setState(() => _selected.contains(p) ? _selected.remove(p) : _selected.add(p)),
      onSkip: _finish,
      onBack: () => Navigator.pop(context),
      onContinue: _finish,
    );
  }
}
