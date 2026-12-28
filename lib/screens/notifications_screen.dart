import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/app_notification.dart';
import '../services/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';

/// Reminders for overdue tasks and updates about what others have done.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = state.today;
    final yesterday = Formatters.dayBefore(today);
    final groups = <String, List<AppNotification>>{};
    for (final item in state.notifications) {
      final group = Formatters.isSameDay(item.createdAt, today)
          ? 'Today'
          : Formatters.isSameDay(item.createdAt, yesterday)
              ? 'Yesterday'
              : 'Earlier';
      groups.putIfAbsent(group, () => []).add(item);
    }
    return AppPage(
      title: 'Notifications',
      subtitle: 'Reminders and updates from your family.',
      children: [
        if (groups.isEmpty)
          const EmptyState(
            icon: Icons.notifications_none,
            title: 'All quiet',
            message: 'Overdue tasks and updates from your family show here.',
          ),
        for (final group in groups.entries) ...[
          Text(group.key, style: AppText.section),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                for (var i = 0; i < group.value.length; i++) ...[
                  if (i > 0)
                    const Divider(
                        height: 17, thickness: 1, color: AppColors.divider),
                  _NotificationRow(
                    item: group.value[i],
                    showDate: group.key == 'Earlier',
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.item, required this.showDate});

  final AppNotification item;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final isReminder = item.type == NotificationType.reminder;
    final date = showDate ? '${Formatters.shortDate(item.createdAt)}, ' : '';
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isReminder ? AppColors.missedTint : AppColors.doneTint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(isReminder ? Icons.schedule : Icons.check,
              size: 20, color: AppColors.navy),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.message, style: AppText.button.copyWith(fontSize: 13)),
              Text(
                '${item.petName} · $date${Formatters.time(item.createdAt)}',
                style: AppText.small.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
