import 'package:flutter/material.dart';

/// A detected ingredient. Shows "(not sure)" for low confidence; the user can remove it.
class ConfidenceChip extends StatelessWidget {
  final String label;
  final double confidence;
  final VoidCallback? onRemove;

  const ConfidenceChip({
    super.key,
    required this.label,
    required this.confidence,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final notSure = confidence < 0.5;
    return InputChip(
      label: Text(notSure ? '$label (not sure)' : label),
      onDeleted: onRemove,
    );
  }
}
