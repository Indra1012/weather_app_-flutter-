import 'package:intl/intl.dart';

/// Utility methods for formatting timestamps into readable text.
class DateFormatter {
  DateFormatter._();

  /// Formats a [DateTime] into a friendly time string (e.g. "3:45 PM").
  static String formatTimeString(DateTime dateTime) {
    return DateFormat('h:mm a').format(dateTime);
  }

  /// Formats a [DateTime] into a full date and time string (e.g. "MMM d, h:mm a").
  static String formatDateTimeString(DateTime dateTime) {
    return DateFormat('MMM d, h:mm a').format(dateTime);
  }
}
