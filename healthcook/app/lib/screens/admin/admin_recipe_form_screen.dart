import 'package:flutter/material.dart';

class AdminRecipeFormScreen extends StatelessWidget {
  const AdminRecipeFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add / edit recipe')),
      body: const Center(child: Text('Add / edit recipe - build from Figma')),
    );
  }
}
