import 'package:flutter/material.dart';

class ProfileHealthScreen extends StatelessWidget {
  const ProfileHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile: Health tab (conditions, allergies, preferences)')),
      body: const Center(child: Text('Profile: Health tab (conditions, allergies, preferences) - build from Figma')),
    );
  }
}
