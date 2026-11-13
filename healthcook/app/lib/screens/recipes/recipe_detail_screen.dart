import 'package:flutter/material.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe detail (save, add to plan)')),
      body: const Center(child: Text('Recipe detail (save, add to plan) - build from Figma')),
    );
  }
}
