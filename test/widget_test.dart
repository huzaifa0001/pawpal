import 'package:flutter_test/flutter_test.dart';
import 'package:pawpal/models/pet.dart';
import 'package:pawpal/models/pet_task.dart';
import 'package:pawpal/services/password_service.dart';
import 'package:pawpal/utils/formatters.dart';
import 'package:pawpal/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('ali@home'), 'Enter a valid email address');
      expect(Validators.email(' ali@example.com '), isNull);
    });

    test('password length', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('required fields and age', () {
      expect(Validators.required('Name')('   '), 'Name is required');
      expect(Validators.required('Name')('Mano'), isNull);
      expect(Validators.age('101'), isNotNull);
      expect(Validators.age('3'), isNull);
    });
  });

  group('Formatters', () {
    test('12-hour clock', () {
      expect(Formatters.clock(0, 5), '12:05 AM');
      expect(Formatters.clock(12, 0), '12:00 PM');
      expect(Formatters.clock(20, 30), '8:30 PM');
    });

    test('database keys', () {
      expect(Formatters.dayKey(DateTime(2026, 1, 9)), '2026-01-09');
      expect(Formatters.timeKey(8, 0), '08:00');
    });

    test('day before the first of a month', () {
      expect(
          Formatters.dayBefore(DateTime(2027, 1, 1)), DateTime(2026, 12, 31));
    });
  });

  group('PetTask', () {
    final task = PetTask(
      petId: 1,
      name: 'Breakfast',
      hour: 8,
      minute: 0,
      createdAt: DateTime(2026, 12, 2, 10),
    );

    test('is not overdue on the day it was added after its time', () {
      expect(task.isOverdue(DateTime(2026, 12, 2, 11)), isFalse);
    });

    test('is overdue the next day once its time has passed', () {
      expect(task.isOverdue(DateTime(2026, 12, 3, 7, 59)), isFalse);
      expect(task.isOverdue(DateTime(2026, 12, 3, 8, 1)), isTrue);
    });

    test('survives being saved and read back', () {
      final copy = PetTask.fromMap(task.toMap());
      expect(copy.timeText, '8:00 AM');
      expect(copy.createdAt, task.createdAt);
    });
  });

  test('pet age uses the right word', () {
    const pet =
        Pet(familyId: 1, name: 'Mano', type: 'Cat', age: 1, ageUnit: 'Years');
    expect(pet.ageText, '1 year');
  });

  test('passwords are salted and repeatable', () {
    final salt = PasswordService.newSalt();
    final hash = PasswordService.hash('secret1', salt);
    expect(PasswordService.hash('secret1', salt), hash);
    expect(PasswordService.hash('secret2', salt) == hash, isFalse);
    expect(PasswordService.hash('secret1', PasswordService.newSalt()) == hash,
        isFalse);
  });
}
