import 'package:flutter/material.dart';

class IngredientDetailScreen extends StatelessWidget {
  const IngredientDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ingredient information (per 100 g)')),
      body: const Center(child: Text('Ingredient information (per 100 g) - build from Figma')),
    );
  }
}
