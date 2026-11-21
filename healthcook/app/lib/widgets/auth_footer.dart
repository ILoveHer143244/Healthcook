import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import 'primary_button.dart';

/// "──── Or Continue with ────" line.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: kFieldBorder)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text('Or Continue with', style: TextStyle(fontSize: 11, color: kHint)),
        ),
        Expanded(child: Divider(color: kFieldBorder)),
      ],
    );
  }
}

/// "Google" button.
///
/// Put the Google "G" icon at: app/assets/images/google_logo.png
/// Google sign-in is not connected yet, so it only shows a message.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinePillButton(
        onPressed: () => ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Google sign-in is not connected yet.'))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/google_logo.png',
              width: 20,
              height: 20,
              errorBuilder: (context, error, stackTrace) => const Text('G', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            const Text('Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

/// "Already have an account? Sign in". Tapping "Sign in" goes back to the Login screen.
class SignInPrompt extends StatelessWidget {
  const SignInPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        const Text('Already have an account? ',
            style: TextStyle(fontSize: 15, color: kTextGrey, fontWeight: FontWeight.w500)),
        GestureDetector(
          onTap: () => Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false),
          child: const Text('Sign in',
              style: TextStyle(fontSize: 15, color: kGreenText, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

/// "By creating an account you agree to our Terms of Service and Privacy Policy".
/// Both links open the Terms & Privacy screen.
class TermsNotice extends StatelessWidget {
  const TermsNotice({super.key});

  @override
  Widget build(BuildContext context) {
    void openTerms() => Navigator.pushNamed(context, Routes.termsPrivacy);
    const small = TextStyle(fontSize: 11, color: kTextDark);
    const link = TextStyle(fontSize: 11, color: kTextDark, decoration: TextDecoration.underline);

    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        const Text('By creating an account you agree to our ', style: small),
        GestureDetector(onTap: openTerms, child: const Text('Terms of Service', style: link)),
        const Text(' and ', style: small),
        GestureDetector(onTap: openTerms, child: const Text('Privacy Policy', style: link)),
      ],
    );
  }
}
