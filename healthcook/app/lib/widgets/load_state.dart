import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'pill_button.dart';

/// Spinner while data loads from the backend.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.padding = 40});
  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(padding),
        child: Center(child: CircularProgressIndicator(color: kGreen)),
      );
}

/// The backend could not be reached or answered with an error. "Try again" loads again.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.cloud_off, size: 40, color: kHint),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: kTextGrey)),
          const SizedBox(height: 14),
          PillButton(label: 'Try again', icon: Icons.refresh, style: PillStyle.outline, height: 34, onPressed: onRetry),
        ],
      ),
    );
  }
}

/// Short message at the bottom of the screen (errors from the backend, "Saved", ...).
void showMessage(BuildContext context, Object message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message.toString())));
}
