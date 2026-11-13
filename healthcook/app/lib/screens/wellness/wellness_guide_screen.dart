import 'package:flutter/material.dart';

class WellnessGuideScreen extends StatelessWidget {
  const WellnessGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wellness Guide (organs)')),
      body: const Center(child: Text('Wellness Guide (organs) - build from Figma')),
    );
  }
}
