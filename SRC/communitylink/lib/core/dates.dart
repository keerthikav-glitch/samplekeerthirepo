import 'package:intl/intl.dart';

/// Returns [value] with the time component removed.
DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

/// Stable database key for a calendar date (yyyy-MM-dd).
String dateKey(DateTime value) => DateFormat('yyyy-MM-dd').format(value);

DateTime parseDateKey(String value) => DateTime.parse(value);

String prettyDate(DateTime value) => DateFormat('EEE, d MMM').format(value);

String fullDate(DateTime value) => DateFormat('EEEE, d MMMM yyyy').format(value);

String shortDate(DateTime value) => DateFormat('d MMM').format(value);

String monthDay(DateTime value) => DateFormat('d MMM yyyy').format(value);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isToday(DateTime value) => isSameDay(value, DateTime.now());

String formatQuantity(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

String peopleLabel(int count) => count == 1 ? '1 person' : '$count people';

String mealsLabel(int count) => count == 1 ? '1 meal' : '$count meals';
