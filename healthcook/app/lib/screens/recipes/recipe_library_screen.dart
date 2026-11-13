import 'package:flutter/material.dart';

class RecipeLibraryScreen extends StatelessWidget {
  const RecipeLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe library (health label filters)')),
      body: const Center(child: Text('Recipe library (health label filters) - build from Figma')),
    );
  }
}
