import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';

/// White rounded input look shared by text fields and dropdowns.
InputDecoration appInputDecoration({String? hint, Widget? suffix}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.inputRadius),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: AppText.input.copyWith(color: AppColors.muted),
    errorStyle: AppText.badge.copyWith(color: AppColors.missedText),
    errorMaxLines: 2,
    filled: true,
    fillColor: AppColors.white,
    hoverColor: AppColors.white,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    suffixIcon: suffix,
    enabledBorder: border(AppColors.inputBorder),
    focusedBorder: border(AppColors.orange, 1.5),
    errorBorder: border(AppColors.missed),
    focusedErrorBorder: border(AppColors.missed, 1.5),
  );
}

/// Small label above any form control.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// Labelled text input with validation. [obscure] adds a show/hide button.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.capitalization = TextCapitalization.none,
    this.inputFormatters,
    this.action = TextInputAction.next,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final bool obscure;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction action;
  final VoidCallback? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final multiline = widget.maxLines > 1;
    return LabeledField(
      label: widget.label,
      child: TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        obscureText: widget.obscure && _hidden,
        autocorrect: !widget.obscure,
        enableSuggestions: !widget.obscure,
        keyboardType: multiline ? TextInputType.multiline : widget.keyboardType,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        textCapitalization: widget.capitalization,
        inputFormatters: widget.inputFormatters,
        textInputAction: multiline ? TextInputAction.newline : widget.action,
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
        style: AppText.input,
        decoration: appInputDecoration(
          hint: widget.hint,
          suffix: widget.obscure
              ? IconButton(
                  tooltip: _hidden ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.mutedText,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null,
        ),
      ),
    );
  }
}

/// Labelled dropdown that matches [AppTextField].
class AppDropdown extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: InputDecorator(
        decoration: appInputDecoration(),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            isExpanded: true,
            style: AppText.input,
            dropdownColor: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.inputRadius),
            icon: const Icon(Icons.keyboard_arrow_down,
                size: 20, color: AppColors.navy),
            items: [
              for (final option in options)
                DropdownMenuItem(value: option, child: Text(option)),
            ],
            onChanged: (option) {
              if (option != null) onChanged(option);
            },
          ),
        ),
      ),
    );
  }
}

/// Labelled box that opens a picker when tapped.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.text,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.inputRadius),
        child: InputDecorator(
          decoration: appInputDecoration(
              suffix: Icon(icon, size: 20, color: AppColors.navy)),
          child: Text(text, style: AppText.input),
        ),
      ),
    );
  }
}
