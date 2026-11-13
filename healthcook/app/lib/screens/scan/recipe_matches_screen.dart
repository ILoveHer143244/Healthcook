import 'package:flutter/material.dart';

class RecipeMatchesScreen extends StatelessWidget {
  const RecipeMatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe matches (match % and missing)')),
      body: const Center(child: Text('Recipe matches (match % and missing) - build from Figma')),
    );
  }
}
