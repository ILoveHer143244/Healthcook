import 'package:flutter/material.dart';

class OnboardingAllergiesScreen extends StatelessWidget {
  const OnboardingAllergiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding 2: Allergies (multi-select, None)')),
      body: const Center(child: Text('Onboarding 2: Allergies (multi-select, None) - build from Figma')),
    );
  }
}
