// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/json.dart' as json;
import 'package:temper_std/regex.dart' as regex;
import 'package:temper_std/temporal.dart' as temporal;

abstract mixin class Shape {}

final class Square implements Shape {
  final int side;

  const Square(this.side);
}

final class Circle implements Shape {}

sealed class Problem extends temper.TemperException {}

final class Positive extends Problem {
  final int n;

  Positive(this.n);

  @override
  String get message => 'positive (n: $n)';
}

final class NotSquare extends Problem {
  @override
  String get message => 'not square';
}

/// Throws a [Positive].
int failing(int n) {
  if (n > 0) {
    throw Positive(n);
  }
  return n;
}

/// Throws a [NotSquare].
Square downcast(Shape s) {
  if (s is Square) {
    return s;
  } else {
    throw NotSquare();
  }
}

int calling(int Function() f) {
  try {
    return f();
  } on Problem {
    return -9;
  }
}

/// Throws a [temper.InvalidCodePoint].
String appending(int codePoint) {
  final sb = StringBuffer();
  temper.appendCodePoint(sb, codePoint);
  return sb.toString();
}

/// Throws a [json.JsonException].
String parsing(String text) {
  json.parseJson(text);
  return 'parsed';
}

/// Throws a [Positive].
int explode(int n) {
  if (n > 0) {
    temper.panic();
  }
  throw Positive(n);
}

int noted(String name) {
  print('$name fallback');
  return -2;
}

/// Throws a [Positive].
int inner() {
  try {
    return explode(1);
  } on Positive {
    return noted('inner');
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
  int zero;
  try {
    zero = failing(0);
  } on Positive {
    zero = -1;
  }
  int a;
  try {
    a = failing(1);
  } on Positive {
    a = -1;
  }
  int b;
  try {
    b = downcast(Circle()).side;
  } on NotSquare {
    b = -2;
  }
  int e;
  try {
    e = temper.stringToInt32('nope');
  } on temper.ParseException {
    e = -5;
  }
  double f;
  try {
    f = temper.stringToFloat64('x');
  } on temper.ParseException {
    f = -6.0;
  }
  String g;
  try {
    g = temper.stringFromCodePoint(1114112);
  } on temper.InvalidCodePoint {
    g = '?';
  }
  final regex.Regex digits = regex.Repeat(
    regex.CodeSet(
      temper.listOf(<regex.CodePart>[regex.CodeRange(48, 57)]),
      false,
    ),
    1,
    null,
    false,
  ).compiled();
  String h;
  String? subject;
  regex.Group? subject2;
  final regex.Match? subject3 = digits.find('none');
  subject2 = subject3 == null ? null : subject3.full;
  subject = subject2 == null ? null : subject2.value;
  h = subject == null ? 'no digits' : subject;
  final int i = calling(() => failing(2));
  print('$a $b $e ${f.compareTo(-6.0) == 0} $g $h $i');
  int k;
  try {
    k = temper.stringToInt64('zz');
  } on temper.ParseException {
    k = -7;
  }
  int l;
  try {
    l = temper.stringToInt32('99999999999');
  } on temper.ParseException {
    l = -8;
  }
  int m;
  try {
    m = temper.float64ToInt32(1e20);
  } on temper.ParseException {
    m = -9;
  }
  int n;
  try {
    n = temper.int64ToInt32(5000000000);
  } on temper.ParseException {
    n = -10;
  }
  final List<int> points = const <int>[65, 1114112];
  String o;
  try {
    o = temper.stringFromCodePoints(points);
  } on temper.InvalidCodePoint catch (e2) {
    o = temper.errorMessage(e2);
  }
  String q;
  try {
    q = appending(-1);
  } on temper.InvalidCodePoint catch (e3) {
    q = temper.errorMessage(e3);
  }
  final builder = <String, int>{};
  int r;
  try {
    r = temper.mapGet(builder, 'x');
  } on temper.MissingKey {
    r = -11;
  }
  String r2;
  try {
    r2 = '${temper.mapRemove(builder, 'y')}';
  } on temper.MissingKey catch (e4) {
    r2 = temper.errorMessage(e4);
  }
  String s;
  try {
    s = temporal.toIsoString(temporal.date(2023, 2, 30));
  } on temporal.InvalidDate {
    s = 'no date';
  }
  String t;
  try {
    t = temporal.toIsoString(temporal.fromIsoString('2023-13-01'));
  } on temporal.InvalidIsoDate {
    t = 'bad date';
  }
  String u;
  try {
    u = parsing('[1,');
  } on json.JsonException {
    u = 'bad json';
  }
  final partial = json.JsonTextProducer();
  partial.startObject();
  String v;
  try {
    v = partial.toJsonString();
  } on json.JsonSyntaxException catch (e5) {
    v = e5.problem;
  }
  print('$k $l $m $n $o $q $r $r2 $s $t $u');
  print(v);
  print('panicking');
  int p;
  try {
    p = inner();
  } on Positive {
    p = -1;
  }
  print('after the panic $p');
}
