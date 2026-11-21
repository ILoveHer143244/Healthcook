import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/rounded_text_field.dart';

/// Figma "Sign up" screens, both steps in one file:
///   Step 1 "Create your account" (name, email, password)
///   Step 2 "Your Health Data" (gender, date of birth, height, weight)
/// Continue on step 2 opens the Health Conditions screen.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 1;
  final _genderController = TextEditingController();
  final _birthController = TextEditingController();

  @override
  void dispose() {
    _genderController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_step == 1) {
      setState(() => _step = 2);
    } else {
      Navigator.pushNamed(context, Routes.onboardingConditions);
    }
  }

  Future<void> _pickGender() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in const ['Male', 'Female', 'Prefer not to say'])
              ListTile(title: Text(g), onTap: () => Navigator.pop(context, g)),
          ],
        ),
      ),
    );
    if (choice != null) _genderController.text = choice;
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date != null) {
      _birthController.text =
          '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Phone back button on step 2 returns to step 1 instead of leaving the screen.
    return PopScope(
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppLogo(),
                    const SizedBox(height: 16),
                    _StepIndicator(step: _step, onStepOneTap: () => setState(() => _step = 1)),
                    const SizedBox(height: 16),
                    if (_step == 1) ..._accountFields() else ..._healthDataFields(),
                    PrimaryButton(label: 'Continue', onPressed: _continue),
                    const SizedBox(height: 16),
                    const OrDivider(),
                    const SizedBox(height: 10),
                    const GoogleButton(),
                    const SizedBox(height: 16),
                    const SignInPrompt(),
                    const SizedBox(height: 10),
                    const TermsNotice(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _accountFields() => const [
        Text('Create your account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kTextDark)),
        Text('Start your wellness journey today', style: TextStyle(fontSize: 15, color: kTextDark)),
        SizedBox(height: 14),
        RoundedTextField(label: 'Full Name', hint: 'Enter your fullname'),
        SizedBox(height: 12),
        RoundedTextField(label: 'Email', hint: 'Enter your email', keyboardType: TextInputType.emailAddress),
        SizedBox(height: 12),
        RoundedTextField(label: 'Password', hint: 'Enter your password', obscureText: true),
        SizedBox(height: 12),
        RoundedTextField(label: 'Confirm password', hint: 'Confirm your password', obscureText: true),
        SizedBox(height: 16),
      ];

  List<Widget> _healthDataFields() => [
        const Text('Your Health Data', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kTextDark)),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: RoundedTextField(
                label: 'Gender',
                controller: _genderController,
                readOnly: true,
                onTap: _pickGender,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: RoundedTextField(
                label: 'Date of birth',
                controller: _birthController,
                readOnly: true,
                onTap: _pickBirthDate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Expanded(child: RoundedTextField(label: 'Height', hint: 'cm', keyboardType: TextInputType.number)),
            SizedBox(width: 20),
            Expanded(child: RoundedTextField(label: 'Weight', hint: 'kg', keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 120),
      ];
}

/// "(1)  (2) Health Data" at the top of the sign-up screens.
class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.onStepOneTap});

  final int step;
  final VoidCallback onStepOneTap;

  @override
  Widget build(BuildContext context) {
    Widget circle(int number) {
      final Color color;
      if (number == step) {
        color = kGreen;
      } else if (number < step) {
        color = kStepDone;
      } else {
        color = kStepInactive;
      }
      return CircleAvatar(
        radius: 12,
        backgroundColor: color,
        child: Text('$number',
            style: TextStyle(color: number > step ? kTextGrey : Colors.white, fontWeight: FontWeight.w600)),
      );
    }

    return Row(
      children: [
        GestureDetector(onTap: onStepOneTap, child: circle(1)),
        const SizedBox(width: 30),
        circle(2),
        const SizedBox(width: 12),
        const Text('Health Data', style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
