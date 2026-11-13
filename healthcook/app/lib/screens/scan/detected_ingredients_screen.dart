import 'package:flutter/material.dart';

class DetectedIngredientsScreen extends StatelessWidget {
  const DetectedIngredientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detected ingredients + pantry checklist')),
      body: const Center(child: Text('Detected ingredients + pantry checklist - build from Figma')),
    );
  }
}
