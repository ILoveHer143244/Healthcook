import 'package:flutter/material.dart';

class AdminRecipesScreen extends StatelessWidget {
  const AdminRecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipes (list + status)')),
      body: const Center(child: Text('Recipes (list + status) - build from Figma')),
    );
  }
}
