/// Family: family name and invite code. Members are the users whose
/// `family_id` points here.
class Family {
  const Family({this.id, required this.name, required this.inviteCode});

  factory Family.fromMap(Map<String, Object?> map) => Family(
        id: map['id'] as int?,
        name: map['name'] as String,
        inviteCode: map['invite_code'] as String,
      );

  final int? id;
  final String name;
  final String inviteCode;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'invite_code': inviteCode,
      };
}
