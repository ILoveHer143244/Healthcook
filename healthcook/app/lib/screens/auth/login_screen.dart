import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/app_colors.dart';
import '../../services/healthcook_api.dart';
import '../../services/session.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_split.dart';
import '../../widgets/load_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/rounded_text_field.dart';

/// Figma "Login" screen. "Log in" checks the email and password with the backend (POST /api/auth/login).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    if (_busy) return;
    final email = _email.text.trim();
    if (email.isEmpty || _password.text.isEmpty) {
      showMessage(context, 'Please enter your email and password.');
      return;
    }
    setState(() => _busy = true);
    try {
      Session.instance.signIn(await HealthCookApi.instance.login(email, _password.text));
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.shell, (_) => false);
    } catch (e) {
      if (mounted) showMessage(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthSplit(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppLogo(vertical: true)),
                      const SizedBox(height: 40),
                      RoundedTextField(
                        label: 'Email Address',
                        hint: 'Enter your email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      RoundedTextField(
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: _password,
                        obscureText: true,
                        onSubmitted: _logIn,
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(label: _busy ? 'Logging in...' : 'Log in', onPressed: _logIn),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.pushNamed(context, Routes.forgotPassword),
                          child: Text('Forgot Password?',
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
                          Text("Don't have an account? ",
                              style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w600)),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(context, Routes.register),
                            child: Text('Create account',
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
        ),
      ),
    );
  }
}
