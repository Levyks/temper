// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/temporal.dart' as temporal;

String checkDate(int year, int month, int day) {
  try {
    return temporal.toIsoString(temporal.date(year, month, day));
  } on temporal.InvalidDate catch (e) {
    return temper.errorMessage(e);
  }
}

String dateCause(int year, int month, int day) {
  try {
    return temporal.toIsoString(temporal.date(year, month, day));
  } on temporal.InvalidDate catch (e) {
    final temporal.InvalidDate invalid = e;
    return temper.errorCause(invalid) == null ? 'no cause' : 'a host cause';
  }
}

String parseCause(String s) {
  try {
    return temporal.toIsoString(temporal.fromIsoString(s));
  } on temporal.InvalidIsoDate catch (e) {
    final temporal.InvalidIsoDate invalid = e;
    String? subject;
    final Exception? subject2 = temper.errorCause(invalid);
    subject = subject2 == null ? null : temper.errorMessage(subject2);
    return subject == null ? 'no cause' : subject;
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final DateTime d = temporal.date(2023, 6, 29);
  print(
    'year    = ${d.year}\nmonth   = ${d.month}\nday     = ${d.day}\nweekday = ${d.weekday}',
  );
  print('ISO 8601: ${temporal.toIsoString(d)}');
  final DateTime yonksAgo = temporal.date(12, 11, 10);
  print('ISO 8601 yonks: ${temporal.toIsoString(yonksAgo)}');
  print('yonksAgo.year = ${yonksAgo.year}');
  final List<int> list = const <int>[1700, 1800, 1900, 2000, 2100, 2400];
  final int length = list.length;
  var i = 0;
  while (i < length) {
    final int y = temper.listGet(list, i);
    i = (i + 1).toSigned(32);
    print(
      '$y: Jan 1 weekday ${temporal.date(y, 1, 1).weekday}, Mar 1 weekday ${temporal.date(y, 3, 1).weekday}',
    );
  }
  print('${checkDate(2024, 2, 29)} ${checkDate(2023, 2, 29)}');
  final List<String> parsed = temper.listMap(
    const <String>['2024-02-29', '2023-02-29', '2023-2-1'],
    (String s) {
      try {
        return temporal.toIsoString(temporal.fromIsoString(s));
      } on temporal.InvalidIsoDate {
        return 'none';
      }
    },
  );
  print(temper.listJoin(parsed, ' ', (String it) => it));
  print('${dateCause(2023, 2, 30)}; parsed: ${parseCause('2023-02-30')}');
  temporal.today();
  final DateTime start = temporal.date(2010, 3, 21);
  final int firstYears =
      temporal.yearsBetween(start, temporal.date(2012, 3, 20));
  print('First years between: $firstYears');
  final int secondYears =
      temporal.yearsBetween(start, temporal.date(2012, 3, 21));
  print('Second years between: $secondYears');
  DateTime rdc;
  try {
    rdc = temporal.fromIsoString('1596-03-31');
  } on temporal.InvalidIsoDate catch (failure) {
    temper.panic('panic', failure);
  }
  print(
    'Happy birthday, René: day=${rdc.day}, month=${rdc.month}, year=${rdc.year}',
  );
}
