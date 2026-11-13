import 'package:flutter/material.dart';

class AdminAddStaffScreen extends StatelessWidget {
  const AdminAddStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add staff account (super-admin only)')),
      body: const Center(child: Text('Add staff account (super-admin only) - build from Figma')),
    );
  }
}
