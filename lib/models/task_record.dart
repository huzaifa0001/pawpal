import 'pet_task.dart';

/// Task Record: task, date, done by, time done.
class TaskRecord {
  const TaskRecord({
    this.id,
    required this.taskId,
    required this.date,
    required this.doneBy,
    required this.doneAt,
    this.doneByName = '',
  });

  factory TaskRecord.fromMap(Map<String, Object?> map) => TaskRecord(
        id: map['id'] as int?,
        taskId: map['task_id'] as int,
        date: map['date'] as String,
        doneBy: map['done_by'] as int,
        doneAt: DateTime.parse(map['done_at'] as String),
        doneByName: (map['done_by_name'] as String?) ?? '',
      );

  final int? id;
  final int taskId;

  /// Day the task was done for, for example `2026-12-02`.
  final String date;
  final int doneBy;
  final DateTime doneAt;

  /// Read from the users table with the record. Not saved again here.
  final String doneByName;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'task_id': taskId,
        'date': date,
        'done_by': doneBy,
        'done_at': doneAt.toIso8601String(),
      };
}

/// One line of the History screen: a task on a day, and its record if done.
class HistoryEntry {
  const HistoryEntry({required this.task, required this.petName, this.record});

  final PetTask task;
  final String petName;
  final TaskRecord? record;
}
