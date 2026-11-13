import 'package:flutter/material.dart';

class OrganDetailScreen extends StatelessWidget {
  const OrganDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Organ detail')),
      body: const Center(child: Text('Organ detail - build from Figma')),
    );
  }
}
