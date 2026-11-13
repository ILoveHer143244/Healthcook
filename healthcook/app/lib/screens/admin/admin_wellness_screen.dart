import 'package:flutter/material.dart';

class AdminWellnessScreen extends StatelessWidget {
  const AdminWellnessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wellness content')),
      body: const Center(child: Text('Wellness content - build from Figma')),
    );
  }
}
