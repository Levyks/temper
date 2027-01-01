import 'temporal.dart';

// Temper's `Date` as Dart's `DateTime`, at midnight UTC.

DateTime? _dateOrNull(int year, int month, int day) {
  final made = DateTime.utc(year, month, day);
  // Dart rolls a day or month out of range over into the next.
  final same = made.year == year && made.month == month && made.day == day;
  return same ? made : null;
}

/// A date, or an [InvalidDate] where there's no such day.
DateTime date(int year, int month, int day) =>
    _dateOrNull(year, month, day) ?? (throw InvalidDate());

final RegExp _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// The date that text such as `2000-12-31` names, or an [InvalidIsoDate].
DateTime fromIsoString(String text) {
  final match = _iso.firstMatch(text);
  if (match == null) throw InvalidIsoDate();
  final parts = [for (var i = 1; i <= 3; i++) int.parse(match[i]!)];
  return _dateOrNull(parts[0], parts[1], parts[2]) ?? (throw InvalidIsoDate());
}

/// A date's text, as `2000-12-31`.
String toIsoString(DateTime date) {
  String digits(int n, int width) {
    final text = '$n'.padLeft(width, '0');
    return n < 0 ? '-${'${-n}'.padLeft(width - 1, '0')}' : text;
  }

  return '${digits(date.year, 4)}-${digits(date.month, 2)}'
      '-${digits(date.day, 2)}';
}

/// Today's date, in UTC.
DateTime today() {
  final now = DateTime.now().toUtc();
  return DateTime.utc(now.year, now.month, now.day);
}

/// The whole years from one date to another.
int yearsBetween(DateTime start, DateTime end) {
  final months = end.month - start.month;
  final early = months < 0 || (months == 0 && end.day < start.day);
  return end.year - start.year - (early ? 1 : 0);
}
