// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

void reportSliceInfo(String s) {
  final start = 0;
  final int end = s.length;
  final int count = temper.stringCountBetween(s, start, end);
  print('Count of code-points for `$s`: $count');
  print('Has at least 0: ${temper.stringHasAtLeast(s, start, end, 0)}');
  print('Has at least 1: ${temper.stringHasAtLeast(s, start, end, 1)}');
  print('Has at least 2: ${temper.stringHasAtLeast(s, start, end, 2)}');
  print('Has at least 3: ${temper.stringHasAtLeast(s, start, end, 3)}');
  print('Has at least 4: ${temper.stringHasAtLeast(s, start, end, 4)}');
  print('Has at least 5: ${temper.stringHasAtLeast(s, start, end, 5)}');
  print('Has at least 6: ${temper.stringHasAtLeast(s, start, end, 6)}');
  print('Has at least 7: ${temper.stringHasAtLeast(s, start, end, 7)}');
  print('Has at least 8: ${temper.stringHasAtLeast(s, start, end, 8)}');
  print('code-points');
  var i = 0;
  while (temper.stringHasIndex(s, i)) {
    final int cp = temper.stringGet(s, i);
    i = temper.stringNext(s, i);
    print('  ${temper.intToString(cp, 16)}');
  }
}

void compareEnds(String message) {
  final start = 0;
  final int end = message.length;
  print('start < end? ${start.compareTo(end) < 0}');
  print('start > end? ${start.compareTo(end) > 0}');
  print('start == start? ${start == start}');
  print('end < end? ${end.compareTo(end) < 0}');
  print('end <= end? ${end.compareTo(end) <= 0}');
}

/// Throws a [temper.InvalidCodePoint].
String fromCodeNoInline(int code) {
  print('From 0x${temper.intToString(code, 16)}');
  return temper.stringFromCodePoint(code);
}

/// Throws a [temper.InvalidCodePoint].
String fromCodesNoInline(List<int> codes) {
  print('From codes');
  return temper.stringFromCodePoints(codes);
}

void checkParse(String string, [int? radix]) {
  String converted;
  try {
    converted = '${radix != null ? temper.stringToInt32(string, radix) : temper.stringToInt32(string)}';
  } on temper.ParseException {
    converted = 'failed';
  }
  print('Parse $string -> $converted');
}

const String hay = 'It was the best of times, it was the worst of times, ...';

int reportFound(String label, String haystack, String needle, [int? start]) {
  start ??= 0;
  final int index = temper.stringIndexOf(haystack, needle, start);
  if (index >= 0) {
    final String before =
        temper.stringSlice(haystack, temper.stringPrev(hay, start), index);
    print('$label: $before...');
    return temper.stringNext(haystack, index);
  } else {
    print('$label: (nope)');
    return 0;
  }
}

int foundAt(String haystack, String needle, [int? start]) {
  start ??= 0;
  final int index = temper.stringIndexOf(haystack, needle, start);
  if (index >= 0) {
    return temper.stringCountBetween(haystack, 0, index);
  } else {
    return -1;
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
  reportSliceInfo('κόσμε𐆊');
  reportSliceInfo('Hi');
  compareEnds('Hi');
  print(temper.stringFromCodePoint(127757));
  print(fromCodeNoInline(127757));
  String t1;
  try {
    t1 = fromCodeNoInline(1114112);
  } on temper.InvalidCodePoint {
    t1 = 'nope';
  }
  print(t1);
  String t2;
  try {
    t2 = fromCodeNoInline(55296);
  } on temper.InvalidCodePoint {
    t2 = 'no to surrogate';
  }
  print(t2);
  print(fromCodesNoInline(const <int>[128059, 8205, 10052, 65039]));
  String t3;
  try {
    t3 = fromCodesNoInline(const <int>[55296, 56320]);
  } on temper.InvalidCodePoint {
    t3 = 'no to surrogates';
  }
  print(t3);
  String t4;
  try {
    t4 = fromCodesNoInline(const <int>[65, -1, 56320]);
  } on temper.InvalidCodePoint catch (e) {
    t4 = temper.errorMessage(e);
  }
  print(t4);
  String t5;
  try {
    t5 = temper.stringFromCodePoint(57343);
  } on temper.InvalidCodePoint catch (e2) {
    t5 = temper.errorMessage(e2);
  }
  print(t5);
  String t6;
  try {
    t6 = '${temper.stringToInt32('x')}';
  } on temper.ParseException catch (e3) {
    t6 = temper.errorMessage(e3);
  }
  print(t6);
  String t7;
  try {
    t7 = '${temper.float64ToInt32(1e300)}';
  } on temper.ParseException catch (e4) {
    t7 = temper.errorMessage(e4);
  }
  print(t7);
  int t8;
  try {
    t8 = temper.stringToInt64('12');
  } on temper.ParseException {
    t8 = -1;
  }
  print('$t8');
  checkParse('-1', null);
  checkParse('2', null);
  checkParse(' 2 ', null);
  checkParse('2.0', null);
  checkParse('2a', null);
  checkParse('0x10', null);
  checkParse('totally', null);
  checkParse('2a', 16);
  checkParse('20', 7);
  checkParse('20', 17);
  checkParse('20', 37);
  checkParse('10', 0);
  checkParse('0', 1);
  String t9;
  try {
    t9 = '${temper.stringToInt64('10', 0)}';
  } on temper.ParseException catch (e5) {
    t9 = temper.errorMessage(e5);
  }
  print(t9);
  int t10;
  try {
    t10 = temper.stringToInt64('10', -2);
  } on temper.ParseException {
    t10 = -1;
  }
  print('$t10');
  final s = 'foo-bar';
  final int after1_2 = temper.stringNext(s, 0);
  final int after2_2 = temper.stringNext(s, after1_2);
  final int after3 = temper.stringNext(s, after2_2);
  final int after4 = temper.stringNext(s, after3);
  final int after4b = temper.stringStep(s, 0, 4);
  final int before1 = temper.stringPrev(s, after4b);
  final int before3 = temper.stringStep(s, before1, -2);
  final int before3b = temper.stringStep(s, before3, 0);
  final int wayBefore = temper.stringStep(s, before3, -100);
  final int wayAfter = temper.stringStep(s, before3, 100);
  print('s[3:]  -> ${temper.stringSlice(s, after3, s.length)}');
  print('s[:3]  -> ${temper.stringSlice(s, 0, after3)}');
  print('s[1:4] -> ${temper.stringSlice(s, after1_2, after4)}');
  print('s[:4]  -> ${temper.stringSlice(s, 0, after4)}');
  print('s[1:4] -> ${temper.stringSlice(s, before3b, after4b)}');
  print('s[-many:many] -> ${temper.stringSlice(s, wayBefore, wayAfter)}');
  final needle = 'time';
  final int after1 = reportFound('found 1', hay, needle);
  final int after2 = reportFound('found 2', hay, needle, after1);
  reportFound('found 3', hay, needle, after2);
  reportFound('hay 2', 'time comes for us all', needle);
  reportFound('hay 3', 'in the nick of time', needle);
  reportFound('hay 4', 'my name is tim', needle);
  reportFound('hay 5', 'tim', needle);
  final nulHay = 'ab\u{0}#\u{0}';
  print('nul: ${foundAt(nulHay, '\u{0}')}');
  final int afterNul = temper.stringNext(
    nulHay,
    temper.stringNext(nulHay, temper.stringNext(nulHay, 0)),
  );
  print('nul again: ${foundAt(nulHay, '\u{0}', afterNul)}');
  print('soft hyphen: ${foundAt('ab\u{AD}#', '\u{AD}')}');
  print('past soft hyphen: ${foundAt('ab\u{AD}#', 'b#')}');
  print('zwj: ${foundAt('a\u{200D}b', 'ab')}');
  print('composed: ${foundAt('é', 'é')}');
}
