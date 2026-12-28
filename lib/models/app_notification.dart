enum NotificationType { reminder, done }

/// Notification: message, pet, date and time.
class AppNotification {
  const AppNotification({
    this.id,
    required this.familyId,
    required this.petId,
    required this.taskId,
    required this.message,
    required this.createdAt,
    required this.type,
    required this.date,
    this.actorId,
    this.petName = '',
  });

  factory AppNotification.fromMap(Map<String, Object?> map) => AppNotification(
        id: map['id'] as int?,
        familyId: map['family_id'] as int,
        petId: map['pet_id'] as int,
        taskId: map['task_id'] as int,
        message: map['message'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        type: NotificationType.values.byName(map['type'] as String),
        date: map['date'] as String,
        actorId: map['actor_id'] as int?,
        petName: (map['pet_name'] as String?) ?? '',
      );

  final int? id;
  final int familyId;
  final int petId;
  final int taskId;
  final String message;
  final DateTime createdAt;
  final NotificationType type;

  /// Day of the task it is about, so each task sends one reminder a day.
  final String date;

  /// Member who ticked the task. They are not notified about themselves.
  final int? actorId;
  final String petName;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'family_id': familyId,
        'pet_id': petId,
        'task_id': taskId,
        'message': message,
        'created_at': createdAt.toIso8601String(),
        'type': type.name,
        'date': date,
        'actor_id': actorId,
      };
}
