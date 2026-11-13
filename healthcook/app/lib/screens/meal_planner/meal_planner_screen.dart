import 'package:flutter/material.dart';

class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly meal planner')),
      body: const Center(child: Text('Weekly meal planner - build from Figma')),
    );
  }
}
