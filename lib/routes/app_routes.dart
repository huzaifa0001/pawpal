import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../models/pet_task.dart';
import '../screens/add_edit_pet_screen.dart';
import '../screens/add_task_screen.dart';
import '../screens/create_join_family_screen.dart';
import '../screens/family_members_screen.dart';
import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/pet_list_screen.dart';
import '../screens/pet_profile_screen.dart';
import '../screens/profile_settings_screen.dart';
import '../screens/registration_screen.dart';
import '../screens/splash_screen.dart';

/// Values passed to the Add Task screen. [task] is null when adding.
class AddTaskArguments {
  const AddTaskArguments({required this.pet, this.task});

  final Pet pet;
  final PetTask? task;
}

/// The 13 screens of the Assignment 2 flow diagram.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String registration = '/registration';
  static const String createJoinFamily = '/create-join-family';
  static const String home = '/home';
  static const String petList = '/pets';
  static const String addEditPet = '/pets/edit';
  static const String petProfile = '/pets/profile';
  static const String addTask = '/pets/task';
  static const String familyMembers = '/family';
  static const String history = '/history';
  static const String notifications = '/notifications';
  static const String profileSettings = '/profile';

  static Route<void> generate(RouteSettings settings) {
    final arguments = settings.arguments;
    final Widget screen = switch (settings.name) {
      login => const LoginScreen(),
      registration => const RegistrationScreen(),
      createJoinFamily => const CreateJoinFamilyScreen(),
      home => const HomeScreen(),
      petList => const PetListScreen(),
      addEditPet => AddEditPetScreen(pet: arguments as Pet?),
      petProfile => PetProfileScreen(petId: arguments! as int),
      addTask => AddTaskScreen(
          pet: (arguments! as AddTaskArguments).pet,
          task: (arguments as AddTaskArguments).task,
        ),
      familyMembers => const FamilyMembersScreen(),
      history => const HistoryScreen(),
      notifications => const NotificationsScreen(),
      profileSettings => const ProfileSettingsScreen(),
      _ => const SplashScreen(),
    };
    return MaterialPageRoute<void>(builder: (_) => screen, settings: settings);
  }
}
