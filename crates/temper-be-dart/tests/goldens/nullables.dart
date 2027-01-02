// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class Node {
  final int value;
  final Node? next;

  const Node(this.value, this.next);

  int last() {
    final Node? n = next;
    if (n == null) {
      return value;
    } else {
      return n.last();
    }
  }
}

String describe(int? x) {
  $init();
  if (x == null) {
    return 'none';
  }
  return 'some ${(x + 1).toSigned(32)}';
}

String? firstWord(String? s) {
  $init();
  if (s != null && s != '') {
    return s;
  } else {
    return null;
  }
}

bool same(String? a, String? b) => a == b;

bool sameInt(int? a, int? b) => a == b;

int parse(String s) {
  try {
    return temper.stringToInt32(s);
  } on temper.ParseException {
    return -1;
  }
}

int halved(String s, int d) {
  try {
    return temper.int32Div(temper.stringToInt32(s), d);
  } on temper.ParseException {
    return -1;
  }
}

sealed class Problem extends temper.TemperException {}

final class Negative extends Problem {
  final int n;

  Negative(this.n);

  @override
  String get message => 'negative (n: $n)';
}

/// Throws a [Negative].
int positive(int n) {
  if (n < 0) {
    throw Negative(n);
  }
  return n;
}

int checked(int n) {
  try {
    return positive(n);
  } on Negative catch (failure) {
    temper.panic('panic', failure);
  }
}

int stops() {
  $init();
  temper.panic();
}

int orZero(int? x) {
  if (x == null) {
    return 0;
  } else {
    return x;
  }
}

String reason(int n, String? why) {
  try {
    positive(n);
    return 'ok';
  } on Negative {
    return why == null ? 'fails' : why;
  }
}

void varying() {
  int? maybe = null;
  print('${maybe == null}');
  maybe = 3;
  print('${maybe != null}');
}

MapEntry<String, int>? pairIf(bool present) {
  if (present) {
    return MapEntry<String, int>('k', 1);
  } else {
    return null;
  }
}

final class Reader {
  int position;

  Reader(this.position);

  /// Throws a [Negative].
  int read(int n) {
    position = (position + 1).toSigned(32);
    return positive(n);
  }
}

int? evenHalf(int n) {
  print('halving $n');
  if (n.remainder(2) == 0) {
    return (n ~/ 2).toSigned(32);
  } else {
    return null;
  }
}

int both(int n) {
  evenHalf(n);
  evenHalf((n + 1).toSigned(32));
  return n;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(describe(null));
  print(describe(41));
  final String? subject = firstWord('hi');
  print(subject == null ? 'nothing' : subject);
  final String? subject2 = firstWord('');
  print(subject2 == null ? 'nothing' : subject2);
  print(
    '${same(null, null)} ${same('a', null)} ${same(null, 'a')} ${same('a', 'a')}',
  );
  print('${sameInt(1, 2)} ${sameInt(3, 3)} ${sameInt(null, 3)}');
  print('${parse('12')} ${parse('x')}');
  print('${halved('12', 2)} ${halved('x', 2)}');
  print('${checked(7)}');
  print('${orZero(null)} ${orZero(5)}');
  varying();
  final list = Node(1, Node(2, Node(3, null)));
  print('${list.last()}');
  final Node? tail = list.next;
  if (tail != null) {
    print('${tail.value}');
  }
  final MapEntry<String, int>? pair = pairIf(true);
  if (pair != null) {
    print('${pair.key} ${pair.value}');
  }
  try {
    positive(-1);
  } on Negative {
    print('negative');
  }
  int fallback;
  try {
    fallback = positive(-2);
  } on Negative {
    fallback = 0;
  }
  print('$fallback');
  print('${reason(1, null)} ${reason(-1, null)} ${reason(-1, 'bad')}');
  final reader = Reader(0);
  final value1 = '${reader.position} ';
  int t1;
  try {
    t1 = reader.read(-1);
  } on Negative {
    t1 = -1;
  }
  final string = '$value1$t1 ${reader.position} ';
  int t2;
  try {
    t2 = reader.read(4);
  } on Negative {
    t2 = -1;
  }
  print('$string$t2 ${reader.position}');
  evenHalf(3);
  evenHalf(4);
  print('both ${both(5)}');
}
