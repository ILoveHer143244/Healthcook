import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_colors.dart';
import '../services/healthcook_api.dart';
import '../services/session.dart';
import 'load_state.dart';

enum HealthSave { saved, declined, failed }

/// Saves the user's conditions / allergies / diet (only the lists that are given).
/// Health data needs the user's consent (Data Privacy Act): if the backend says it is missing,
/// the consent question is shown once and the save is tried again.
Future<HealthSave> saveHealthWithConsent(
  BuildContext context, {
  List<String>? conditions,
  List<String>? allergies,
  List<String>? preferences,
}) async {
  final api = HealthCookApi.instance;
  Future<void> save() async => Session.instance.updateHealth(
        await api.saveHealth(conditions: conditions, allergies: allergies, preferences: preferences),
      );

  try {
    await save();
    return HealthSave.saved;
  } on ApiException catch (e) {
    if (!e.needsConsent) {
      if (context.mounted) showMessage(context, e);
      return HealthSave.failed;
    }
  }

  if (!context.mounted) return HealthSave.failed;
  final agreed = await showHealthConsentDialog(context);
  if (agreed != true) return HealthSave.declined;
  try {
    await api.giveHealthConsent(true);
    await save();
    return HealthSave.saved;
  } on ApiException catch (e) {
    if (context.mounted) showMessage(context, e);
    return HealthSave.failed;
  }
}

/// "Use your health information?" Agree / Not now.
Future<bool?> showHealthConsentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Use your health information?'),
      content: const Text(
        'HealthCook uses your health conditions, allergies and diet preference only to warn you about recipes '
        'that may not suit you and to plan safer meals. You can change your choices any time in Profile.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Not now')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: kGreenText),
          child: const Text('I agree'),
        ),
      ],
    ),
  );
}
