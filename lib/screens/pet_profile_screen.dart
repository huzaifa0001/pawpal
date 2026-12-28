import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/pet.dart';
import '../models/pet_task.dart';
import '../models/task_record.dart';
import '../routes/app_routes.dart';
import '../services/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/feedback.dart';
import '../widgets/photo_box.dart';
import '../widgets/reusable_buttons.dart';

/// One pet's details and today's shared checklist.
class PetProfileScreen extends StatefulWidget {
  const PetProfileScreen({super.key, required this.petId});

  final int petId;

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> with ActionRunner {
  void _openTask(Pet pet, [PetTask? task]) =>
      Navigator.pushNamed(context, AppRoutes.addTask,
          arguments: AddTaskArguments(pet: pet, task: task));

  Future<void> _complete(PetTask task) async {
    final state = AppScope.read(context);
    await run(() => state.completeTask(task),
        success: '${task.name} is done. Your family can see it now.');
  }

  Future<void> _undo(PetTask task) async {
    final state = AppScope.read(context);
    await run(() => state.undoTask(task),
        success: '${task.name} is back on the list.');
  }

  Future<void> _delete(PetTask task) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${task.name}?',
      message: 'It will be removed from the daily checklist for the whole '
          'family. Past days stay in History.',
    );
    if (!confirmed || !mounted) return;
    final state = AppScope.read(context);
    await run(() => state.deleteTask(task),
        success: '${task.name} was deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pet = state.petById(widget.petId);
    if (pet == null) {
      return const AppPage(
        title: 'Pet not found',
        subtitle: 'This pet was removed.',
        children: [],
      );
    }
    final tasks = state.tasksFor(pet.id!);
    final done = tasks.where((task) => state.recordFor(task) != null).length;
    return AppPage(
      title: '${pet.name}’s world',
      subtitle: Formatters.longDate(state.today),
      children: [
        _PetHeader(pet: pet),
        if (pet.careNotes.isNotEmpty)
          MessageCard(title: 'Care notes', message: pet.careNotes),
        Row(
          children: [
            Expanded(child: Text('Daily checklist', style: AppText.section)),
            if (tasks.isNotEmpty)
              Text('$done of ${tasks.length} done', style: AppText.label),
          ],
        ),
        if (tasks.isEmpty)
          EmptyState(
            icon: Icons.checklist,
            title: 'No daily tasks yet',
            message: 'Add meals, water, walks or medicine for ${pet.name}.',
          )
        else
          CareProgressBar(done: done, total: tasks.length),
        for (final task in tasks)
          _TaskCard(
            task: task,
            record: state.recordFor(task),
            overdue: state.isOverdue(task),
            busy: busy,
            onDone: () => _complete(task),
            onUndo: () => _undo(task),
            onEdit: () => _openTask(pet, task),
            onDelete: () => _delete(task),
          ),
        AppButton(
          label: 'Add Task',
          icon: Icons.add,
          kind: ButtonKind.secondary,
          onPressed: () => _openTask(pet),
        ),
      ],
    );
  }
}

class _PetHeader extends StatelessWidget {
  const _PetHeader({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.navy,
      child: Row(
        children: [
          PhotoBox(photo: pet.photo, size: 100),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.name,
                    style: AppText.pageTitle
                        .copyWith(fontSize: 24, color: AppColors.white)),
                const SizedBox(height: 8),
                StatusBadge(label: '${pet.type} · ${pet.ageText}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.record,
    required this.overdue,
    required this.busy,
    required this.onDone,
    required this.onUndo,
    required this.onEdit,
    required this.onDelete,
  });

  final PetTask task;
  final TaskRecord? record;
  final bool overdue;
  final bool busy;
  final VoidCallback onDone;
  final VoidCallback onUndo;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final record = this.record;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(task.name, style: AppText.itemTitle)),
              const SizedBox(width: 8),
              if (record != null)
                const StatusBadge.done()
              else if (overdue)
                const StatusBadge.missed(label: 'Overdue')
              else
                const StatusBadge.pending(),
              EditDeleteMenu(
                  label: task.name, onEdit: onEdit, onDelete: onDelete),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: record == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Every day at ${task.timeText}',
                          style: AppText.small),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Done',
                        icon: Icons.check,
                        onPressed: busy ? null : onDone,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      const Icon(Icons.check,
                          size: 16, color: AppColors.doneText),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Done by ${record.doneByName} at '
                          '${Formatters.time(record.doneAt)}',
                          style:
                              AppText.small.copyWith(color: AppColors.doneText),
                        ),
                      ),
                      TextButton(
                        onPressed: busy ? null : onUndo,
                        child: const Text('Undo'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
