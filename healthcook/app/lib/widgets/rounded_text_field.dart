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

/// The same rounded field as [RoundedTextField], but a drop-down list that opens under the field (Gender).
/// The choice is kept in [controller], so the screens read and reset it like a text field.
class RoundedDropdownField extends StatelessWidget {
  const RoundedDropdownField({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    this.hint = 'Select',
  });

  final String label;
  final TextEditingController controller;
  final List<String> options;
  final String hint;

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
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final current = value.text;
            // A saved value that is not in the list (e.g. from an older version) is still shown.
            final items = [...options, if (current.isNotEmpty && !options.contains(current)) current];
            return DropdownButtonFormField<String>(
              key: ValueKey(current), // shows the new value when the screen resets the field (Cancel)
              initialValue: current.isEmpty ? null : current,
              isExpanded: true,
              hint: Text(hint, style: TextStyle(color: kHint)),
              icon: const Icon(Icons.keyboard_arrow_down),
              borderRadius: BorderRadius.circular(14),
              dropdownColor: kSurface,
              style: TextStyle(fontSize: 16, color: kTextDark),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                enabledBorder: border(kFieldBorder),
                focusedBorder: border(kGreen, 1.5),
              ),
              items: [for (final o in items) DropdownMenuItem(value: o, child: Text(o))],
              onChanged: (v) => controller.text = v ?? '',
            );
          },
        ),
      ],
    );
  }
}
