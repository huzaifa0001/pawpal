import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';

/// The four Figma card styles: white, peach, light blue and navy.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSizes.cardPadding),
  });

  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (color == AppColors.white)
            const BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
        ],
      ),
      child: Material(
        color: color,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Card with a bold line and a smaller line under it.
class MessageCard extends StatelessWidget {
  const MessageCard({
    super.key,
    required this.title,
    required this.message,
    this.color = AppColors.lightBlue,
    this.child,
  });

  final String title;
  final String message;
  final Color color;

  /// Optional extra content under the message, such as a button.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = color == AppColors.navy;
    return AppCard(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: dark
                ? AppText.cardTitle.copyWith(color: AppColors.white)
                : AppText.itemTitle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: dark
                ? AppText.small.copyWith(color: AppColors.white)
                : AppText.small,
          ),
          if (child != null) ...[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}

/// Shown when a list has no records yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
                color: AppColors.peach, shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: AppColors.navy),
          ),
          const SizedBox(height: 14),
          Text(title, style: AppText.section, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: AppText.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Small rounded label such as Done, Pending or Missed.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.color = AppColors.peach,
    this.textColor = AppColors.navy,
  });

  const StatusBadge.done({super.key})
      : label = 'Done',
        color = AppColors.doneTint,
        textColor = AppColors.doneText;

  const StatusBadge.pending({super.key})
      : label = 'Pending',
        color = AppColors.peach,
        textColor = AppColors.navy;

  const StatusBadge.missed({super.key, this.label = 'Missed'})
      : color = AppColors.missedTint,
        textColor = AppColors.missedText;

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSizes.badgeRadius),
      ),
      child: Text(label, style: AppText.badge.copyWith(color: textColor)),
    );
  }
}

/// Rounded progress bar.
class CareProgressBar extends StatelessWidget {
  const CareProgressBar({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: total == 0 ? 0 : done / total,
        minHeight: 7,
        color: done == total ? AppColors.done : AppColors.orange,
        backgroundColor: AppColors.peach,
      ),
    );
  }
}
