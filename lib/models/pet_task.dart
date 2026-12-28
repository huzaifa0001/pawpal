import '../utils/formatters.dart';

/// Task: task name, pet, time. Repeats every day.
class PetTask {
  const PetTask({
    this.id,
    required this.petId,
    required this.name,
    required this.hour,
    required this.minute,
    required this.createdAt,
  });

  factory PetTask.fromMap(Map<String, Object?> map) {
    final parts = (map['time'] as String).split(':');
    return PetTask(
      id: map['id'] as int?,
      petId: map['pet_id'] as int,
      name: map['name'] as String,
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  final int? id;
  final int petId;
  final String name;
  final int hour;
  final int minute;
  final DateTime createdAt;

  String get timeText => Formatters.clock(hour, minute);

  DateTime dueOn(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  /// False on days before the task existed, and on its first day when it was
  /// added after its own time had already passed.
  bool wasExpectedOn(DateTime day) => !createdAt.isAfter(dueOn(day));

  bool isOverdue(DateTime now) => wasExpectedOn(now) && now.isAfter(dueOn(now));

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'pet_id': petId,
        'name': name,
        'time': Formatters.timeKey(hour, minute),
        'created_at': createdAt.toIso8601String(),
      };
}
