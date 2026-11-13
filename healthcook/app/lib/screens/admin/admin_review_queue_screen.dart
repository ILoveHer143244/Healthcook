import 'package:flutter/material.dart';

class AdminReviewQueueScreen extends StatelessWidget {
  const AdminReviewQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review queue (dietitian)')),
      body: const Center(child: Text('Review queue (dietitian) - build from Figma')),
    );
  }
}
