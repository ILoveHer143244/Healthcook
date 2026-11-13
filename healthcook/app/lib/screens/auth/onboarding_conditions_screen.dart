import 'package:flutter/material.dart';

class OnboardingConditionsScreen extends StatelessWidget {
  const OnboardingConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding 1: Health conditions (multi-select, None)')),
      body: const Center(child: Text('Onboarding 1: Health conditions (multi-select, None) - build from Figma')),
    );
  }
}
