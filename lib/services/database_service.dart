import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/family.dart';
import '../models/pet.dart';
import '../models/pet_task.dart';
import '../models/task_record.dart';
import '../utils/formatters.dart';

/// All SQLite access. Nothing outside this file writes SQL.
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  Database? _database;

  Future<Database> get _db async => _database ??= await _open();

  /// Opens the database. Called from the splash screen.
  Future<void> init() async => _db;

  Future<Database> _open() async {
    final folder = await getDatabasesPath();
    return openDatabase(
      p.join(folder, AppConstants.databaseName),
      version: AppConstants.databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE families (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        invite_code TEXT NOT NULL UNIQUE
      )''');
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        photo TEXT,
        family_id INTEGER REFERENCES families (id),
        joined_at TEXT,
        reminders_on INTEGER NOT NULL DEFAULT 1,
        activity_on INTEGER NOT NULL DEFAULT 1
      )''');
    // Deleted pets and tasks keep their row (deleted_at) so that the history
    // of past days stays complete.
    await db.execute('''
      CREATE TABLE pets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        family_id INTEGER NOT NULL REFERENCES families (id),
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        photo TEXT,
        age INTEGER NOT NULL,
        age_unit TEXT NOT NULL,
        care_notes TEXT NOT NULL,
        deleted_at TEXT
      )''');
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pet_id INTEGER NOT NULL REFERENCES pets (id),
        name TEXT NOT NULL,
        time TEXT NOT NULL,
        created_at TEXT NOT NULL,
        deleted_at TEXT
      )''');
    await db.execute('''
      CREATE TABLE task_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL REFERENCES tasks (id),
        date TEXT NOT NULL,
        done_by INTEGER NOT NULL REFERENCES users (id),
        done_at TEXT NOT NULL,
        UNIQUE (task_id, date)
      )''');
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        family_id INTEGER NOT NULL REFERENCES families (id),
        pet_id INTEGER NOT NULL REFERENCES pets (id),
        task_id INTEGER NOT NULL REFERENCES tasks (id),
        message TEXT NOT NULL,
        created_at TEXT NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        actor_id INTEGER REFERENCES users (id),
        UNIQUE (task_id, date, type)
      )''');
  }

  // ---------------------------------------------------------------- Users

  Future<AppUser> insertUser(AppUser user) async {
    final id = await (await _db).insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  Future<AppUser?> userByEmail(String email) async {
    final rows = await (await _db)
        .query('users', where: 'email = ?', whereArgs: [email], limit: 1);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<void> updateUser(AppUser user) async {
    await (await _db)
        .update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  // ------------------------------------------------------------- Families

  Future<Family> insertFamily(Family family) async {
    final id = await (await _db).insert('families', family.toMap());
    return Family(id: id, name: family.name, inviteCode: family.inviteCode);
  }

  Future<Family?> familyById(int id) async {
    final rows = await (await _db)
        .query('families', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Family.fromMap(rows.first);
  }

  Future<Family?> familyByCode(String code) async {
    final rows = await (await _db).query('families',
        where: 'invite_code = ?', whereArgs: [code], limit: 1);
    return rows.isEmpty ? null : Family.fromMap(rows.first);
  }

  Future<List<AppUser>> membersOf(int familyId) async {
    final rows = await (await _db).query('users',
        where: 'family_id = ?', whereArgs: [familyId], orderBy: 'joined_at');
    return rows.map(AppUser.fromMap).toList();
  }

  // ----------------------------------------------------------------- Pets

  Future<void> insertPet(Pet pet) async {
    await (await _db).insert('pets', pet.toMap());
  }

  Future<List<Pet>> petsOf(int familyId) async {
    final rows = await (await _db).query('pets',
        where: 'family_id = ? AND deleted_at IS NULL',
        whereArgs: [familyId],
        orderBy: 'id');
    return rows.map(Pet.fromMap).toList();
  }

  Future<void> updatePet(Pet pet) async {
    await (await _db)
        .update('pets', pet.toMap(), where: 'id = ?', whereArgs: [pet.id]);
  }

  Future<void> deletePet(int petId, DateTime now) async {
    final deleted = {'deleted_at': now.toIso8601String()};
    await (await _db).transaction((txn) async {
      await txn.update('tasks', deleted,
          where: 'pet_id = ? AND deleted_at IS NULL', whereArgs: [petId]);
      await txn.update('pets', deleted, where: 'id = ?', whereArgs: [petId]);
    });
  }

  // ---------------------------------------------------------------- Tasks

  Future<void> insertTask(PetTask task) async {
    await (await _db).insert('tasks', task.toMap());
  }

  Future<List<PetTask>> tasksOf(int familyId) async {
    final rows = await (await _db).rawQuery('''
      SELECT t.* FROM tasks t
      JOIN pets p ON p.id = t.pet_id
      WHERE p.family_id = ? AND p.deleted_at IS NULL AND t.deleted_at IS NULL
      ORDER BY t.time, t.id''', [familyId]);
    return rows.map(PetTask.fromMap).toList();
  }

  /// Also clears today's reminder, because the task may have a new time.
  Future<void> updateTask(PetTask task, DateTime today) async {
    await (await _db).transaction((txn) async {
      await txn
          .update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
      await txn.delete('notifications',
          where: 'task_id = ? AND date = ? AND type = ?',
          whereArgs: [
            task.id,
            Formatters.dayKey(today),
            NotificationType.reminder.name,
          ]);
    });
  }

  Future<void> deleteTask(int taskId, DateTime now) async {
    await (await _db).update('tasks', {'deleted_at': now.toIso8601String()},
        where: 'id = ?', whereArgs: [taskId]);
  }

  // --------------------------------------------------------- Task records

  static const String _recordColumns = '''
      r.id, r.task_id, r.date, r.done_by, r.done_at, u.name AS done_by_name''';

  Future<List<TaskRecord>> recordsOf(int familyId, DateTime day) async {
    final rows = await (await _db).rawQuery('''
      SELECT $_recordColumns FROM task_records r
      JOIN tasks t ON t.id = r.task_id
      JOIN pets p ON p.id = t.pet_id
      JOIN users u ON u.id = r.done_by
      WHERE p.family_id = ? AND r.date = ?''',
        [familyId, Formatters.dayKey(day)]);
    return rows.map(TaskRecord.fromMap).toList();
  }

  /// Saves the record and its notification together. Returns false when
  /// somebody else already completed the task that day.
  Future<bool> completeTask(
      TaskRecord record, AppNotification notification) async {
    return (await _db).transaction((txn) async {
      final existing = await txn.query('task_records',
          where: 'task_id = ? AND date = ?',
          whereArgs: [record.taskId, record.date]);
      if (existing.isNotEmpty) return false;
      await txn.insert('task_records', record.toMap());
      await txn.insert('notifications', notification.toMap());
      return true;
    });
  }

  Future<void> undoTask(int taskId, String date) async {
    await (await _db).transaction((txn) async {
      await txn.delete('task_records',
          where: 'task_id = ? AND date = ?', whereArgs: [taskId, date]);
      await txn.delete('notifications',
          where: 'task_id = ? AND date = ? AND type = ?',
          whereArgs: [taskId, date, NotificationType.done.name]);
    });
  }

  /// Every task that was on the checklist on [day], with its record if done.
  Future<List<HistoryEntry>> historyOf(int familyId, DateTime day) async {
    final dayEnd = DateTime(day.year, day.month, day.day + 1).toIso8601String();
    final rows = await (await _db).rawQuery('''
      SELECT t.id AS t_id, t.pet_id, t.name, t.time, t.created_at,
             p.name AS pet_name, $_recordColumns
      FROM tasks t
      JOIN pets p ON p.id = t.pet_id
      LEFT JOIN task_records r ON r.task_id = t.id AND r.date = ?
      LEFT JOIN users u ON u.id = r.done_by
      WHERE p.family_id = ?
        AND (r.id IS NOT NULL
             OR (t.created_at < ?
                 AND (t.deleted_at IS NULL OR t.deleted_at >= ?)))
      ORDER BY t.time, t.id''',
        [Formatters.dayKey(day), familyId, dayEnd, dayEnd]);
    return [
      for (final row in rows)
        HistoryEntry(
          task: PetTask.fromMap({...row, 'id': row['t_id']}),
          petName: row['pet_name'] as String,
          record: row['done_at'] == null ? null : TaskRecord.fromMap(row),
        ),
    ];
  }

  // -------------------------------------------------------- Notifications

  /// The unique key on (task, date, type) keeps this to one reminder a day.
  Future<void> insertReminder(AppNotification notification) async {
    await (await _db).insert('notifications', notification.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<AppNotification>> notificationsFor(AppUser user) async {
    final rows = await (await _db).rawQuery('''
      SELECT n.*, p.name AS pet_name FROM notifications n
      JOIN pets p ON p.id = n.pet_id
      WHERE n.family_id = ?
        AND (n.actor_id IS NULL OR n.actor_id != ?)
        AND n.created_at >= ?
      ORDER BY n.created_at DESC, n.id DESC
      LIMIT 100''', [
      user.familyId,
      user.id,
      user.joinedAt?.toIso8601String() ?? '',
    ]);
    return rows
        .map(AppNotification.fromMap)
        .where((n) => n.type == NotificationType.reminder
            ? user.remindersOn
            : user.activityOn)
        .toList();
  }
}
