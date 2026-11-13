import 'package:flutter/material.dart';

class AdminIngredientsScreen extends StatelessWidget {
  const AdminIngredientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ingredients')),
      body: const Center(child: Text('Ingredients - build from Figma')),
    );
  }
}
