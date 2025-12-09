import 'package:intl/intl.dart';

class DateTimeFormatter {
  static String formatDate(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy hh:mm a').format(dateTime);
  }

  static String formatMonthDay(DateTime dateTime) {
    return DateFormat('MMM dd').format(dateTime);
  }

  static String formatDayName(DateTime dateTime) {
    return DateFormat('EEEE').format(dateTime);
  }

  static String formatShortDayName(DateTime dateTime) {
    return DateFormat('EEE').format(dateTime);
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return isSameDay(dateTime, now);
  }

  static bool isTomorrow(DateTime dateTime) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return isSameDay(dateTime, tomorrow);
  }
}
