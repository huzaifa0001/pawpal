import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';

enum ButtonKind { primary, secondary, plain }

/// Full-width Figma button: orange, peach or white. Shows a spinner and
/// ignores taps while [busy].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.primary,
    this.icon,
    this.busy = false,
    this.singleLine = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final IconData? icon;
  final bool busy;

  /// Shrinks a long label to fit instead of wrapping it. Used by tabs.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      ButtonKind.primary => AppColors.orange,
      ButtonKind.secondary => AppColors.peach,
      ButtonKind.plain => AppColors.white,
    };
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.navy,
        disabledBackgroundColor: busy ? color : AppColors.disabled,
        disabledForegroundColor: busy ? AppColors.navy : AppColors.mutedText,
        minimumSize: const Size.fromHeight(AppSizes.controlHeight),
        padding: const EdgeInsets.all(12),
        elevation: 0,
        textStyle: AppText.button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        ),
      ),
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.navy),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: singleLine
                      ? FittedBox(fit: BoxFit.scaleDown, child: Text(label))
                      : Text(label, textAlign: TextAlign.center),
                ),
              ],
            ),
    );
  }
}

/// Row of equal tabs. The selected one is peach, the others are white.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              label: labels[i],
              singleLine: true,
              kind: i == selected ? ButtonKind.secondary : ButtonKind.plain,
              onPressed: () => onSelected(i),
            ),
          ),
        ],
      ],
    );
  }
}

/// Figma toggle: orange when on, grey when off.
class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(minHeight: AppSizes.controlHeight),
            child: Row(
              children: [
                Expanded(child: Text(label, style: AppText.label)),
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 44,
                  height: 24,
                  padding: const EdgeInsets.all(3),
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: value ? AppColors.orange : AppColors.divider,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
