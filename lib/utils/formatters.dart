/// Date and time text used across the app.
class Formatters {
  const Formatters._();

  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const List<String> _days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', //
    'Friday', 'Saturday', 'Sunday',
  ];

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// Day as stored in the database, for example `2026-12-02`.
  static String dayKey(DateTime d) =>
      '${d.year}-${_two(d.month)}-${_two(d.day)}';

  /// Task time as stored in the database, for example `08:00`.
  static String timeKey(int hour, int minute) =>
      '${_two(hour)}:${_two(minute)}';

  /// `8:05 AM`
  static String clock(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:${_two(minute)} ${hour < 12 ? 'AM' : 'PM'}';
  }

  static String time(DateTime d) => clock(d.hour, d.minute);

  /// `Wednesday, 2 December`
  static String longDate(DateTime d) =>
      '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

  /// `2 Dec`
  static String shortDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1].substring(0, 3)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime dayBefore(DateTime d) => DateTime(d.year, d.month, d.day - 1);
}
