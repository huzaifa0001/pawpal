/// User: name, email, password, profile photo.
class AppUser {
  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    this.photo,
    this.familyId,
    this.joinedAt,
    this.remindersOn = true,
    this.activityOn = true,
  });

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        passwordSalt: map['password_salt'] as String,
        photo: map['photo'] as String?,
        familyId: map['family_id'] as int?,
        joinedAt: map['joined_at'] == null
            ? null
            : DateTime.parse(map['joined_at'] as String),
        remindersOn: map['reminders_on'] == 1,
        activityOn: map['activity_on'] == 1,
      );

  final int? id;
  final String name;
  final String email;

  /// The password itself is never stored, only a salted hash of it.
  final String passwordHash;
  final String passwordSalt;

  /// File name inside the app's photo folder.
  final String? photo;
  final int? familyId;
  final DateTime? joinedAt;

  /// Notification settings from the Profile and Settings screen.
  final bool remindersOn;
  final bool activityOn;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
        'photo': photo,
        'family_id': familyId,
        'joined_at': joinedAt?.toIso8601String(),
        'reminders_on': remindersOn ? 1 : 0,
        'activity_on': activityOn ? 1 : 0,
      };

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    String? photo,
    int? familyId,
    DateTime? joinedAt,
    bool? remindersOn,
    bool? activityOn,
  }) =>
      AppUser(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        passwordHash: passwordHash ?? this.passwordHash,
        passwordSalt: passwordSalt ?? this.passwordSalt,
        photo: photo ?? this.photo,
        familyId: familyId ?? this.familyId,
        joinedAt: joinedAt ?? this.joinedAt,
        remindersOn: remindersOn ?? this.remindersOn,
        activityOn: activityOn ?? this.activityOn,
      );
}
