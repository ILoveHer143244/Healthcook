import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/rounded_text_field.dart';

/// Figma "Login" screen.
/// For now "Log in" goes straight to the app (no backend check yet).
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(vertical: true)),
                  const SizedBox(height: 40),
                  const RoundedTextField(
                    label: 'Email Address',
                    hint: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  const RoundedTextField(label: 'Password', hint: 'Enter your password', obscureText: true),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Log in',
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Routes.shell, (_) => false),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(context, Routes.forgotPassword),
                      child: const Text('Forgot Password?',
                          style: TextStyle(color: kGreenText, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const OrDivider(),
                  const SizedBox(height: 10),
                  const GoogleButton(),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text("Don't have an account? ",
                          style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600)),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, Routes.register),
                        child: const Text('Create account',
                            style: TextStyle(color: kGreenText, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
