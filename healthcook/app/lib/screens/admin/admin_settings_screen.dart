import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../services/admin_dummy_data.dart';
import '../../widgets/primary_button.dart';
import 'admin_widgets.dart';

/// Figma "Admin settings": profile photo, display name, and the login email (read-only).
/// Later: PUT /api/profile for the name, and a photo upload to Cloudinary through the backend.
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _name = TextEditingController(text: AdminDummyData.adminName);
  final _email = TextEditingController(text: AdminDummyData.adminEmail);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      showAdminMessage(context, 'Display name cannot be empty.');
      return;
    }
    showAdminMessage(context, 'Changes saved.');
  }

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      page: AdminPage.settings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AdminPageHeader(title: 'Settings', subtitle: 'Update your admin profile'),
          AdminCard(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Profile photo',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: kTextGrey)),
                    const SizedBox(height: 14),
                    Center(
                      child: Tooltip(
                        message: 'Change photo',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => showAdminMessage(context, 'Photo upload will work once the backend is connected.'),
                          child: Container(
                            width: 80,
                            height: 70,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: kTextGrey),
                            ),
                            child: const Icon(Icons.camera_alt_outlined, color: kGreen, size: 26),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AdminField(
                      label: 'Display name',
                      helper: 'This is how your name appears across the admin panel.',
                      controller: _name,
                      filled: true,
                    ),
                    const SizedBox(height: 28),
                    AdminField(
                      label: 'Email address',
                      helper: 'Your login email — cannot be changed here.',
                      controller: _email,
                      readOnly: true,
                      filled: true,
                    ),
                    const SizedBox(height: 28),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(width: 180, child: PrimaryButton(label: 'Save Changes', onPressed: _save, height: 40)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
