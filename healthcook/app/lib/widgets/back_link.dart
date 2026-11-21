import 'package:flutter/material.dart';
import '../core/theme.dart';

/// The "<" back arrow at the top-left of detail screens.
/// With a [label], it reads "< Back to Heart" in grey.
class BackLink extends StatelessWidget {
  const BackLink({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_back_ios_new, size: 16, color: label == null ? kTextDark : kHint),
            if (label != null) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Text(label!,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, color: kHint)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Title with an optional "View All" on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.actionLabel, this.onAction, this.subtitle});

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kTextDark)),
              if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 11, color: kTextGrey)),
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(foregroundColor: kTextDark),
            child: Text(actionLabel!, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}
