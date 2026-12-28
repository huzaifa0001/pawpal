import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/family.dart';
import '../models/pet.dart';
import '../models/pet_task.dart';
import '../models/task_record.dart';
import '../utils/formatters.dart';
import 'database_service.dart';
import 'password_service.dart';

/// A problem the user can understand and fix, shown as it is on screen.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything the screens show. Each change is written to the database first
/// and then read back, so the UI always matches what is saved.
class AppState extends ChangeNotifier with WidgetsBindingObserver {
  final DatabaseService _db = DatabaseService.instance;
  Timer? _timer;

  AppUser? _user;
  Family? _family;
  DateTime _today = DateTime.now();
  List<AppUser> _members = const [];
  List<Pet> _pets = const [];
  List<PetTask> _tasks = const [];
  Map<int, TaskRecord> _records = const {};
  List<AppNotification> _notifications = const [];

  AppUser? get user => _user;
  Family? get family => _family;
  DateTime get today => _today;
  List<AppUser> get members => _members;
  List<Pet> get pets => _pets;
  List<PetTask> get tasks => _tasks;
  List<AppNotification> get notifications => _notifications;

  Pet? petById(int id) {
    for (final pet in _pets) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  List<PetTask> tasksFor(int petId) =>
      _tasks.where((task) => task.petId == petId).toList();

  /// Today's record for a task, or null while it is still to be done.
  TaskRecord? recordFor(PetTask task) => _records[task.id];

  bool isOverdue(PetTask task) =>
      recordFor(task) == null && task.isOverdue(DateTime.now());

  // -------------------------------------------------------------- Account

  Future<void> login(String email, String password) async {
    final found = await _db.userByEmail(_cleanEmail(email));
    if (found == null || !_matches(found, password)) {
      throw const AppException('Email or password is incorrect.');
    }
    await _startSession(found);
  }

  Future<void> register(String name, String email, String password) async {
    final address = _cleanEmail(email);
    if (await _db.userByEmail(address) != null) {
      throw const AppException('An account with this email already exists.');
    }
    final salt = PasswordService.newSalt();
    final created = await _db.insertUser(AppUser(
      name: name.trim(),
      email: address,
      passwordHash: PasswordService.hash(password, salt),
      passwordSalt: salt,
    ));
    await _startSession(created);
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String currentPassword = '',
    String newPassword = '',
  }) async {
    final current = _user!;
    final address = _cleanEmail(email);
    if (address != current.email && await _db.userByEmail(address) != null) {
      throw const AppException('An account with this email already exists.');
    }
    var updated = current.copyWith(name: name.trim(), email: address);
    if (newPassword.isNotEmpty) {
      if (!_matches(current, currentPassword)) {
        throw const AppException('Your current password is incorrect.');
      }
      final salt = PasswordService.newSalt();
      updated = updated.copyWith(
        passwordHash: PasswordService.hash(newPassword, salt),
        passwordSalt: salt,
      );
    }
    await _saveUser(updated);
  }

  Future<void> setProfilePhoto(String photo) =>
      _saveUser(_user!.copyWith(photo: photo));

  Future<void> setReminders(bool on) =>
      _saveUser(_user!.copyWith(remindersOn: on));

  Future<void> setActivity(bool on) =>
      _saveUser(_user!.copyWith(activityOn: on));

  void logout() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
    _user = null;
    _family = null;
    _members = const [];
    _pets = const [];
    _tasks = const [];
    _records = const {};
    _notifications = const [];
    notifyListeners();
  }

  // --------------------------------------------------------------- Family

  Future<void> createFamily(String name) async {
    var code = _newInviteCode();
    while (await _db.familyByCode(code) != null) {
      code = _newInviteCode();
    }
    final created =
        await _db.insertFamily(Family(name: name.trim(), inviteCode: code));
    await _enterFamily(created);
  }

  Future<void> joinFamily(String code) async {
    final found = await _db.familyByCode(code.trim().toUpperCase());
    if (found == null) {
      throw const AppException('No family uses this invite code.');
    }
    await _enterFamily(found);
  }

  // ----------------------------------------------------------------- Pets

  Future<void> savePet({
    Pet? existing,
    required String name,
    required String type,
    required int age,
    required String ageUnit,
    required String careNotes,
    String? photo,
  }) async {
    final pet = Pet(
      id: existing?.id,
      familyId: _family!.id!,
      name: name.trim(),
      type: type,
      photo: photo,
      age: age,
      ageUnit: ageUnit,
      careNotes: careNotes.trim(),
    );
    existing == null ? await _db.insertPet(pet) : await _db.updatePet(pet);
    await refresh();
  }

  Future<void> deletePet(Pet pet) async {
    await _db.deletePet(pet.id!, DateTime.now());
    await refresh();
  }

  // ---------------------------------------------------------------- Tasks

  Future<void> saveTask({
    PetTask? existing,
    required int petId,
    required String name,
    required int hour,
    required int minute,
  }) async {
    final task = PetTask(
      id: existing?.id,
      petId: petId,
      name: name.trim(),
      hour: hour,
      minute: minute,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
    existing == null
        ? await _db.insertTask(task)
        : await _db.updateTask(task, DateTime.now());
    await refresh();
  }

  Future<void> deleteTask(PetTask task) async {
    await _db.deleteTask(task.id!, DateTime.now());
    await refresh();
  }

  Future<void> completeTask(PetTask task) async {
    final now = DateTime.now();
    final date = Formatters.dayKey(now);
    final saved = await _db.completeTask(
      TaskRecord(taskId: task.id!, date: date, doneBy: _user!.id!, doneAt: now),
      AppNotification(
        familyId: _family!.id!,
        petId: task.petId,
        taskId: task.id!,
        message: _doneMessage(task),
        createdAt: now,
        type: NotificationType.done,
        date: date,
        actorId: _user!.id,
      ),
    );
    await refresh();
    if (!saved) {
      final by = recordFor(task)?.doneByName ?? 'someone';
      throw AppException('Already done by $by.');
    }
  }

  Future<void> undoTask(PetTask task) async {
    final record = recordFor(task);
    if (record == null) return;
    await _db.undoTask(task.id!, record.date);
    await refresh();
  }

  Future<List<HistoryEntry>> history(DateTime day) async {
    final entries = await _db.historyOf(_family!.id!, day);
    return entries
        .where((e) => e.record != null || e.task.wasExpectedOn(day))
        .toList();
  }

  // -------------------------------------------------------------- Refresh

  /// Reads the family's data again and adds reminders for overdue tasks.
  Future<void> refresh() async {
    final familyId = _family?.id;
    if (familyId == null) return;
    final now = DateTime.now();
    final pets = await _db.petsOf(familyId);
    final tasks = await _db.tasksOf(familyId);
    final records = {
      for (final record in await _db.recordsOf(familyId, now))
        record.taskId: record,
    };
    for (final task in tasks) {
      if (records.containsKey(task.id) || !task.isOverdue(now)) continue;
      await _db.insertReminder(AppNotification(
        familyId: familyId,
        petId: task.petId,
        taskId: task.id!,
        message: '${task.name} is overdue',
        createdAt: task.dueOn(now),
        type: NotificationType.reminder,
        date: Formatters.dayKey(now),
      ));
    }
    final members = await _db.membersOf(familyId);
    // The user may have logged out while the database was being read.
    if (_family?.id != familyId || _user == null) return;
    final notifications = await _db.notificationsFor(_user!);
    if (_family?.id != familyId || _user == null) return;
    _today = now;
    _pets = pets;
    _tasks = tasks;
    _records = records;
    _members = members;
    _notifications = notifications;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshQuietly();
  }

  /// Background refresh. A failure here is retried on the next tick.
  Future<void> _refreshQuietly() async {
    try {
      await refresh();
    } catch (error) {
      debugPrint('Background refresh failed: $error');
    }
  }

  Future<void> _startSession(AppUser user) async {
    if (_user != null) logout();
    _user = user;
    final familyId = user.familyId;
    if (familyId != null) await _openFamily((await _db.familyById(familyId))!);
    notifyListeners();
  }

  Future<void> _enterFamily(Family family) async {
    final updated =
        _user!.copyWith(familyId: family.id, joinedAt: DateTime.now());
    await _db.updateUser(updated);
    _user = updated;
    await _openFamily(family);
  }

  Future<void> _openFamily(Family family) async {
    _family = family;
    await refresh();
    WidgetsBinding.instance.addObserver(this);
    _timer?.cancel();
    _timer =
        Timer.periodic(AppConstants.refreshInterval, (_) => _refreshQuietly());
  }

  Future<void> _saveUser(AppUser updated) async {
    await _db.updateUser(updated);
    _user = updated;
    await refresh();
  }

  bool _matches(AppUser user, String password) =>
      PasswordService.hash(password, user.passwordSalt) == user.passwordHash;

  String _cleanEmail(String email) => email.trim().toLowerCase();

  String _doneMessage(PetTask task) {
    final who = _user!.firstName;
    final pet = petById(task.petId)?.name ?? 'your pet';
    final isMeal =
        RegExp(r'breakfast|lunch|dinner|meal|food|feed', caseSensitive: false)
            .hasMatch(task.name);
    return isMeal
        ? '$who fed $pet · ${task.name}'
        : '$who completed ${task.name} for $pet';
  }

  /// Leaves out letters and digits that look alike (0/O, 1/I).
  String _newInviteCode() {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(AppConstants.inviteCodeLength,
        (_) => letters[random.nextInt(letters.length)]).join();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Gives every screen access to the [AppState] and rebuilds it on changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// Use in `build`: the widget rebuilds when the state changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Use in button handlers: reads the state without rebuilding.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
