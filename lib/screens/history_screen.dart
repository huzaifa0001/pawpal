import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/task_record.dart';
import '../services/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/reusable_buttons.dart';

/// Daily log of who did what.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _day = DateTime.now();
  Future<List<HistoryEntry>>? _entries;

  /// Runs when the screen opens and again whenever the shared data changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entries = AppScope.of(context).history(_day);
  }

  void _show(DateTime day) {
    final state = AppScope.read(context);
    setState(() {
      _day = day;
      _entries = state.history(day);
    });
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) _show(picked);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final yesterday = Formatters.dayBefore(now);
    final isToday = Formatters.isSameDay(_day, now);
    final selected = isToday
        ? 0
        : Formatters.isSameDay(_day, yesterday)
            ? 1
            : 2;
    return AppPage(
      title: 'Care history',
      subtitle: Formatters.longDate(_day),
      children: [
        SegmentedTabs(
          labels: [
            'Today',
            'Yesterday',
            selected == 2 ? Formatters.shortDate(_day) : 'Pick a day',
          ],
          selected: selected,
          onSelected: (index) => switch (index) {
            0 => _show(now),
            1 => _show(yesterday),
            _ => _pickDay(),
          },
        ),
        FutureBuilder<List<HistoryEntry>>(
          future: _entries,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Column(
                children: [
                  const EmptyState(
                    icon: Icons.error_outline,
                    title: 'History did not load',
                    message: 'Please try again.',
                  ),
                  const SizedBox(height: AppSizes.gap),
                  AppButton(label: 'Try again', onPressed: () => _show(_day)),
                ],
              );
            }
            final entries = snapshot.data;
            if (entries == null) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                    child: CircularProgressIndicator(color: AppColors.orange)),
              );
            }
            if (entries.isEmpty) {
              return const EmptyState(
                icon: Icons.history,
                title: 'Nothing here',
                message: 'There were no tasks on this day.',
              );
            }
            return Column(
              children: [
                for (final entry in entries) ...[
                  _HistoryCard(entry: entry, isToday: isToday),
                  const SizedBox(height: AppSizes.gap),
                ],
                const MessageCard(
                  title: 'One shared history.',
                  message: 'No second guesses about who did what.',
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry, required this.isToday});

  final HistoryEntry entry;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final record = entry.record;
    final missed = !isToday || entry.task.isOverdue(DateTime.now());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                record != null ? Icons.check : Icons.schedule,
                size: 20,
                color:
                    record != null ? AppColors.doneText : AppColors.mutedText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  record != null
                      ? Formatters.time(record.doneAt)
                      : 'Due ${entry.task.timeText}',
                  style: AppText.label.copyWith(
                    color: record != null
                        ? AppColors.doneText
                        : AppColors.mutedText,
                  ),
                ),
              ),
              if (record != null)
                const StatusBadge.done()
              else if (missed)
                StatusBadge.missed(label: isToday ? 'Overdue' : 'Missed')
              else
                const StatusBadge.pending(),
            ],
          ),
          const SizedBox(height: 8),
          Text('${entry.petName} · ${entry.task.name}',
              style: AppText.itemTitle),
          const SizedBox(height: 4),
          Text(
            record != null
                ? 'Done by ${record.doneByName}'
                : missed && !isToday
                    ? 'Nobody ticked this task'
                    : 'Not done yet',
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}
