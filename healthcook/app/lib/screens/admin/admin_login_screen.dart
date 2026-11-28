import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../widgets/app_image.dart';
import '../../widgets/primary_button.dart';
import 'admin_widgets.dart';

/// Figma "Admin Login": food photo on the left, staff sign-in on the right.
/// Open it in the browser at  http://localhost:<port>/#/admin-login
///
/// Later: POST /api/auth/login, then open the Dashboard only when the role is
/// admin / super_admin / reviewer, and Change Password first when mustChangePassword is true.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() => Navigator.of(context).pushReplacementNamed(Routes.adminDashboard);

  @override
  Widget build(BuildContext context) {
    return AdminSplitPage(
      formWidth: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AppImage('assets/images/logo.png', width: 90, height: 90, fit: BoxFit.contain)),
          const SizedBox(height: 10),
          const Text('SYSTEM ADMINISTRATOR',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: kBrandFont, fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 28),
          AdminField(label: 'Email Address', hint: 'Enter your email', controller: _email),
          const SizedBox(height: 16),
          AdminField(label: 'Password', hint: 'Enter your password', controller: _password, obscureText: true),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Sign in', onPressed: _signIn, height: 42),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, Routes.forgotPassword),
              style: TextButton.styleFrom(foregroundColor: kGreenText),
              child: const Text('Forgot Password?', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
