import 'package:flutter/material.dart';

class AdminStaffScreen extends StatelessWidget {
  const AdminStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff (super-admin only)')),
      body: const Center(child: Text('Staff (super-admin only) - build from Figma')),
    );
  }
}
