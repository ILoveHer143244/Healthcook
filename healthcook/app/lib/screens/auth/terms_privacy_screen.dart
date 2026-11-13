import 'package:flutter/material.dart';

class TermsPrivacyScreen extends StatelessWidget {
  const TermsPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms and Privacy Policy')),
      body: const Center(child: Text('Terms and Privacy Policy - build from Figma')),
    );
  }
}
