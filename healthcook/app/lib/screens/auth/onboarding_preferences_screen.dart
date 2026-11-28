import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../widgets/health_consent.dart';
import '../../widgets/load_state.dart';
import 'onboarding_layout.dart';

/// Figma "Health goal" / Diet Preference screen.
/// The "< 1 2 >" pager shows more preferences on the same screen.
/// Continue or Skip saves the conditions, allergies and diet chosen during sign-up (asking for the
/// health data consent first) and opens the app. Back returns to Allergies.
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
  Set<String> get _selected => SignUpChoices.preferences;
  bool _saving = false;

  Future<void> _finish({required bool skip}) async {
    if (_saving) return;
    if (skip) _selected.clear();
    final nothingChosen = [SignUpChoices.conditions, SignUpChoices.allergies, SignUpChoices.preferences]
        .every((s) => s.isEmpty || (s.length == 1 && s.contains('None')));
    if (!nothingChosen) {
      setState(() => _saving = true);
      final result = await saveHealthWithConsent(
        context,
        conditions: SignUpChoices.conditions.toList(),
        allergies: SignUpChoices.allergies.toList(),
        preferences: SignUpChoices.preferences.toList(),
      );
      if (mounted) setState(() => _saving = false);
      if (result == HealthSave.failed) return; // the error is shown; stay so they can try again
      if (result == HealthSave.declined && mounted) {
        // "Not now" on the consent question: nothing was saved, so no recipe will be flagged for them yet.
        showMessage(context, 'Your health choices were not saved. You can add them later in Profile.');
      }
    }
    SignUpChoices.clear();
    if (mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.shell, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      subtitle: 'Diet Preference',
      caption: 'Select your diet preference',
      options: _preferences,
      selected: _selected,
      onToggle: (p) => setState(() => _selected.contains(p) ? _selected.remove(p) : _selected.add(p)),
      onSkip: () => _finish(skip: true),
      onBack: () => Navigator.pop(context),
      onContinue: () => _finish(skip: false),
    );
  }
}
