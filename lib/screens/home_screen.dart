import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../models/pet.dart';
import '../models/pet_task.dart';
import '../routes/app_routes.dart';
import '../services/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/home_navigation_bar.dart';
import '../widgets/photo_box.dart';

/// Today's checklist progress for every pet.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(int hour) {
    if (hour < 12) return 'Morning';
    return hour < 17 ? 'Afternoon' : 'Evening';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    if (user == null) return const Scaffold();

    final overdue = state.tasks.where(state.isOverdue).toList();
    return AppPage(
      title: '${_greeting(state.today.hour)}, ${user.firstName}',
      subtitle: '${Formatters.longDate(state.today)} · Let’s care together.',
      bottomBar: const HomeNavigationBar(),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          icon: const Icon(Icons.notifications_none,
              size: 26, color: AppColors.navy),
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.notifications),
        ),
        IconButton(
          tooltip: 'Profile and settings',
          icon: PhotoBox(
              photo: user.photo,
              size: 34,
              icon: Icons.person_outline,
              circle: true),
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.profileSettings),
        ),
      ],
      children: [
        _TodayCard(state: state),
        if (overdue.isNotEmpty)
          MessageCard(
            title: overdue.length == 1
                ? '${overdue.first.name} is overdue'
                : '${overdue.length} tasks are overdue',
            message: overdue
                .map((task) =>
                    '${state.petById(task.petId)?.name} · ${task.name}, '
                    '${task.timeText}')
                .join('\n'),
          ),
        if (state.pets.isEmpty)
          const EmptyState(
            icon: Icons.pets,
            title: 'No pets yet',
            message: 'Tap Pets below to add your first pet.',
          )
        else ...[
          Text('Your pets today', style: AppText.section),
          for (final pet in state.pets) _PetProgress(state: state, pet: pet),
        ],
        if (state.tasks.isNotEmpty) ...[
          Text('Today’s tasks', style: AppText.section),
          for (final task in state.tasks) _TaskRow(state: state, task: task),
        ],
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final total = state.tasks.length;
    final done =
        state.tasks.where((task) => state.recordFor(task) != null).length;
    return AppCard(
      color: AppColors.navy,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'A happy pack starts with a little teamwork.',
                  style: AppText.cardTitle
                      .copyWith(fontSize: 20, color: AppColors.white),
                ),
              ),
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: Image.asset(AppConstants.dogImage,
                    width: 86, height: 86, fit: BoxFit.cover),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  total == 0
                      ? 'No tasks for today'
                      : '$done of $total tasks done',
                  style: AppText.small.copyWith(color: AppColors.white),
                ),
              ),
              if (total > 0)
                StatusBadge(
                  label: done == total ? 'All done' : '${total - done} to go',
                  color: AppColors.orange,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PetProgress extends StatelessWidget {
  const _PetProgress({required this.state, required this.pet});

  final AppState state;
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final tasks = state.tasksFor(pet.id!);
    final done = tasks.where((task) => state.recordFor(task) != null).length;
    return AppCard(
      child: Row(
        children: [
          PhotoBox(photo: pet.photo, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.name, style: AppText.itemTitle),
                const SizedBox(height: 2),
                Text(
                  tasks.isEmpty
                      ? 'No daily tasks yet'
                      : '$done of ${tasks.length} done',
                  style: AppText.small,
                ),
                if (tasks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CareProgressBar(done: done, total: tasks.length),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.state, required this.task});

  final AppState state;
  final PetTask task;

  @override
  Widget build(BuildContext context) {
    final record = state.recordFor(task);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.petById(task.petId)?.name} · ${task.name}',
                  style: AppText.input
                      .copyWith(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  record == null
                      ? task.timeText
                      : 'Done by ${record.doneByName} at '
                          '${Formatters.time(record.doneAt)}',
                  style: AppText.small.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (record != null)
            const StatusBadge.done()
          else if (state.isOverdue(task))
            const StatusBadge.missed(label: 'Overdue')
          else
            const StatusBadge.pending(),
        ],
      ),
    );
  }
}
