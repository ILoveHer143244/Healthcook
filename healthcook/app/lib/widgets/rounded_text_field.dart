import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Label above a rounded (pill) text field, as in the Figma sign-up and login screens.
class RoundedTextField extends StatelessWidget {
  const RoundedTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onSubmitted,
    this.suffixIcon,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;

  /// readOnly + onTap: the field opens a picker instead of the keyboard (Gender, Date of birth).
  final bool readOnly;
  final VoidCallback? onTap;

  /// Enter on the keyboard (website) or the keyboard's done button (phone), e.g. to log in.
  final VoidCallback? onSubmitted;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kTextDark)),
        ),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          textInputAction: onSubmitted == null ? null : TextInputAction.done,
          onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: kHint),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            suffixIcon: suffixIcon,
            enabledBorder: border(kFieldBorder),
            focusedBorder: border(kGreen, 1.5),
          ),
        ),
      ],
    );
  }
}
