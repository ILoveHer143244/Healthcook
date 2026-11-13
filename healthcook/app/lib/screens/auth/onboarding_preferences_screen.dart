import 'package:flutter/material.dart';

class OnboardingPreferencesScreen extends StatelessWidget {
  const OnboardingPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding 3: Preferences')),
      body: const Center(child: Text('Onboarding 3: Preferences - build from Figma')),
    );
  }
}
