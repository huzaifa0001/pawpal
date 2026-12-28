/// Fixed values shared by more than one part of the app.
class AppConstants {
  const AppConstants._();

  static const String appName = 'PawPal';
  static const String databaseName = 'pawpal.db';
  static const int databaseVersion = 1;

  static const int minPasswordLength = 6;
  static const int inviteCodeLength = 6;

  static const Duration splashDuration = Duration(seconds: 2);

  /// How often the app looks for overdue tasks and for a new day.
  static const Duration refreshInterval = Duration(seconds: 30);

  static const List<String> petTypes = [
    'Dog',
    'Cat',
    'Bird',
    'Rabbit',
    'Fish',
    'Other',
  ];
  static const List<String> ageUnits = ['Years', 'Months'];

  static const String dogImage = 'assets/images/dog.png';
  static const String catImage = 'assets/images/cat.png';
  static const String logo = 'assets/icons/pawpal_logo.png';
}
