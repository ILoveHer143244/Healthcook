import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/user_profile.dart';
import '../../services/healthcook_api.dart';
import '../../services/session.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_split.dart';
import '../../widgets/load_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/rounded_text_field.dart';
import 'onboarding_layout.dart';

/// Figma "Sign up" screens, both steps in one file:
///   Step 1 "Create your account" (name, email, password)
///   Step 2 "Your Health Data" (gender, date of birth, height, weight)
/// Continue on step 2 creates the account (POST /api/auth/register) and opens the Health Conditions screen.
/// Height and weight are not saved yet (the database has no columns for them).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 1;
  bool _busy = false;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _genderController = TextEditingController();
  final _birthController = TextEditingController();
  DateTime? _birthDate;

  /// The account made on step 2. Back on the Health Conditions screen returns here, and Continue
  /// must not try to create the same account again ("email already exists").
  UserProfile? _created;
  String _createdPassword = '';

  @override
  void initState() {
    super.initState();
    SignUpChoices.clear(); // a new sign-up starts with nothing chosen
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm, _genderController, _birthController]) {
      c.dispose();
    }
    super.dispose();
  }

  /// What is wrong on step 1, or null.
  String? _accountProblem() {
    if (_name.text.trim().isEmpty) return 'Please enter your full name.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())) return 'Please enter a valid email.';
    if (_password.text.length < 8) return 'The password needs at least 8 characters.';
    if (_password.text != _confirm.text) return 'The passwords do not match.';
    if (_created != null && _password.text != _createdPassword) {
      return 'Your account is already created, so the password cannot be changed here.';
    }
    return null;
  }

  Future<void> _continue() async {
    if (_step == 1) {
      final problem = _accountProblem();
      if (problem != null) return showMessage(context, problem);
      setState(() => _step = 2);
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final api = HealthCookApi.instance;
      final gender = _genderController.text;
      final sex = gender.isEmpty || gender == 'Prefer not to say' ? null : gender;
      final profile = _created == null
          ? await api.register(
              fullName: _name.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
              birthYear: _birthDate?.year,
              sex: sex,
            )
          // Came back from the next screen: keep the account, save any change to the fields.
          : await api.updatePersonal(
              fullName: _name.text.trim(),
              email: _email.text.trim(),
              birthYear: _birthDate?.year,
              sex: sex,
            );
      if (_created == null) _createdPassword = _password.text;
      _created = profile;
      Session.instance.signIn(profile);
      if (mounted) Navigator.pushNamed(context, Routes.onboardingConditions);
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e);
      if (e.statusCode == 409 || e.statusCode == 400) setState(() => _step = 1); // e.g. email already used
    } finally {
      if (mounted) setState(() => _busy = false);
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
      _birthDate = date;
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
        body: AuthSplit(
          child: SafeArea(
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
                      PrimaryButton(label: _busy ? 'Creating account...' : 'Continue', onPressed: _continue),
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
      ),
    );
  }

  List<Widget> _accountFields() => [
        Text('Create your account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kTextDark)),
        Text('Start your wellness journey today', style: TextStyle(fontSize: 15, color: kTextDark)),
        const SizedBox(height: 14),
        RoundedTextField(label: 'Full Name', hint: 'Enter your fullname', controller: _name),
        const SizedBox(height: 12),
        RoundedTextField(
            label: 'Email', hint: 'Enter your email', controller: _email, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 12),
        RoundedTextField(label: 'Password', hint: 'At least 8 characters', controller: _password, obscureText: true),
        const SizedBox(height: 12),
        RoundedTextField(
            label: 'Confirm password',
            hint: 'Confirm your password',
            controller: _confirm,
            obscureText: true,
            onSubmitted: _continue),
        const SizedBox(height: 16),
      ];

  List<Widget> _healthDataFields() => [
        Text('Your Health Data', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kTextDark)),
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
        Text('Health Data', style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
