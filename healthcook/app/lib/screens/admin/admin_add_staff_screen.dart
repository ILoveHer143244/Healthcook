import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../widgets/app_image.dart';
import '../../widgets/back_link.dart';
import '../../widgets/primary_button.dart';
import 'admin_widgets.dart';

/// Figma "Admin Create": Add Staff Account (opened from Users > "+ ADD STAFF").
/// Only a super_admin may create staff. The new account must change the temporary
/// password at first login.
///
/// Later: POST /api/admin/staff { fullName, email, temporaryPassword, role }.
class AdminAddStaffScreen extends StatefulWidget {
  const AdminAddStaffScreen({super.key});

  @override
  State<AdminAddStaffScreen> createState() => _AdminAddStaffScreenState();
}

class _AdminAddStaffScreenState extends State<AdminAddStaffScreen> {
  static const _roles = ['Admin', 'Reviewer (Dietitian)'];

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _role;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Returns what is wrong, or null when the form is fine.
  String? _problem() {
    if ([_name, _email, _password, _confirm].any((c) => c.text.trim().isEmpty) || _role == null) {
      return 'Please fill in every field.';
    }
    if (!_email.text.contains('@')) return 'Please enter a valid email address.';
    if (_password.text.length < 8) return 'The temporary password needs at least 8 characters.';
    if (_password.text != _confirm.text) return 'The passwords do not match.';
    return null;
  }

  void _create() {
    final problem = _problem();
    if (problem != null) {
      showAdminMessage(context, problem);
      return;
    }
    showAdminMessage(context, 'Staff account created for ${_email.text.trim()}.');
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final roleField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Admin Role', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _role,
          isExpanded: true,
          hint: const Text('Enter your Role', style: TextStyle(color: kHint, fontSize: 12)),
          icon: const Icon(Icons.keyboard_arrow_down),
          borderRadius: BorderRadius.circular(12),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kAdminBorder)),
            focusedBorder:
                OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kGreen)),
          ),
          items: [
            for (final r in _roles)
              DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13))),
          ],
          onChanged: (r) => setState(() => _role = r),
        ),
      ],
    );

    return AdminSplitPage(
      formWidth: 400,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(alignment: Alignment.centerLeft, child: BackLink(label: 'Back to Users')),
          const Center(child: AppImage('assets/images/logo.png', width: 80, height: 80, fit: BoxFit.contain)),
          const SizedBox(height: 8),
          const Text('Add Staff Account',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),
          ResponsiveRow(minWidth: 170, spacing: 14, children: [
            AdminField(label: 'Full Name', hint: 'Enter your fullname', controller: _name),
            AdminField(label: 'Email Address', hint: 'Enter your email', controller: _email),
          ]),
          const SizedBox(height: 14),
          ResponsiveRow(minWidth: 170, spacing: 14, children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminField(
                    label: 'Temporary Password', hint: 'Enter your password', controller: _password, obscureText: true),
                const SizedBox(height: 4),
                const Text('Staff will be asked to change this password at first login.',
                    style: TextStyle(fontSize: 10, color: kTextGrey)),
              ],
            ),
            AdminField(label: 'Confirm Password', hint: 'Enter your password', controller: _confirm, obscureText: true),
          ]),
          const SizedBox(height: 14),
          ResponsiveRow(minWidth: 170, spacing: 14, children: [roleField, const SizedBox()]),
          const SizedBox(height: 28),
          Center(
            child: SizedBox(width: 260, child: PrimaryButton(label: 'Create Account', onPressed: _create, height: 40)),
          ),
          const SizedBox(height: 20),
          const Divider(color: kTextGrey),
        ],
      ),
    );
  }
}
