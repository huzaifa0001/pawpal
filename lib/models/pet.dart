/// Pet: name, type, photo, age, care notes.
class Pet {
  const Pet({
    this.id,
    required this.familyId,
    required this.name,
    required this.type,
    this.photo,
    required this.age,
    required this.ageUnit,
    this.careNotes = '',
  });

  factory Pet.fromMap(Map<String, Object?> map) => Pet(
        id: map['id'] as int?,
        familyId: map['family_id'] as int,
        name: map['name'] as String,
        type: map['type'] as String,
        photo: map['photo'] as String?,
        age: map['age'] as int,
        ageUnit: map['age_unit'] as String,
        careNotes: map['care_notes'] as String,
      );

  final int? id;
  final int familyId;
  final String name;
  final String type;

  /// File name inside the app's photo folder.
  final String? photo;
  final int age;

  /// `Years` or `Months`.
  final String ageUnit;
  final String careNotes;

  String get ageText {
    final unit = ageUnit.toLowerCase();
    return '$age ${age == 1 ? unit.substring(0, unit.length - 1) : unit}';
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'family_id': familyId,
        'name': name,
        'type': type,
        'photo': photo,
        'age': age,
        'age_unit': ageUnit,
        'care_notes': careNotes,
      };
}
