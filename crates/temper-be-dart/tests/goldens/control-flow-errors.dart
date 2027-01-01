// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class Problem extends temper.TemperException {}

final class Missing extends Problem {
  @override
  String get message => 'missing';
}

/// Throws a [Missing].
int more(int? x) {
  throw Missing();
}

/// Throws a [Missing].
String something(String? x) {
  if (x != null) {
    return x;
  } else {
    throw Missing();
  }
}

void report(String? x) {
  String message;
  try {
    message = something(x);
  } on Missing {
    message = 'null';
  }
  String suffix;
  try {
    suffix = '${more(x != null ? 1 : 0)}';
  } on Missing {
    suffix = '';
  }
  print('$message$suffix');
}

/// Throws a [Missing].
int calcRows(int cols, int total) {
  print('calcRows($cols, $total)');
  if (temper.intMod(total, cols) != 0) {
    throw Missing();
  }
  return temper.int32Div(total, cols);
}

/// Throws a [temper.ParseException].
int parsed(String s) => temper.stringToInt32(s);

/// Throws a [temper.ParseException].
int countBelow(String s) {
  var i = 0;
  while (i < parsed(s)) {
    i = (i + 1).toSigned(32);
  }
  return i;
}

/// Throws a [Missing].
int firstOver(int n) {
  var i = 0;
  while (i < 9) {
    i = (i + 1).toSigned(32);
    if (i > n) {
      break;
    }
  }
  return i;
}

/// Throws a [Missing].
int sumSkipping(int n) {
  var sum = 0;
  var i = 0;
  while (i < 5) {
    if (i == n) {
      i = (i + 1).toSigned(32);
      continue;
    }
    sum = (sum + i).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  return sum;
}

/// Throws a [Missing].
int tenTimes(int n) {
  var i = 0;
  while (i < 9) {
    if (i == n) {
      return temper.int32Mul(i, 10);
    }
    i = (i + 1).toSigned(32);
  }
  throw Missing();
}

bool isNone(int? r) => r == null;

String viaOrElse(int n) {
  int t1;
  try {
    t1 = firstOver(n);
  } on Missing {
    t1 = -1;
  }
  final value1 = '$t1 ';
  int t2;
  try {
    t2 = sumSkipping(n);
  } on Missing {
    t2 = -1;
  }
  final string1 = '$value1$t2 ';
  int t3;
  try {
    t3 = tenTimes(n);
  } on Missing {
    t3 = -1;
  }
  return '$string1$t3';
}

Never unreachableInt() {
  temper.panic();
}

/// Throws a [Missing].
Never failAs<T>(T fallback) {
  throw Missing();
}

/// Throws a [Missing].
Never bail() {
  throw Missing();
}

String? noName() => null;

Never stop() {
  temper.panic();
}

/// Throws a [Missing].
int half(int n) {
  if (n.remainder(2) != 0) {
    bail();
  }
  if (n < 0) {
    return failAs(n);
  } else {
    return (n ~/ 2).toSigned(32);
  }
}

int pick(bool b) {
  if (b) {
    return 1;
  } else {
    return unreachableInt();
  }
}

String? named(bool b) {
  if (b) {
    return 'named';
  } else {
    return noName();
  }
}

int chosen(bool b) {
  int x;
  if (b) {
    x = 3;
    print('chosen');
  } else {
    unreachableInt();
  }
  return x;
}

String shout(String? s) {
  if (s == null) {
    stop();
  }
  final String t = s!;
  return '$t!';
}

void branch(int a, int b) {
  final String c = a == 0
      ? b == 0 ? '00' : b == 1 ? '01' : b == 2 ? '02' : '0x'
      : a == 1 ? '1x' : a == 2 ? '2x' : a == 3 ? '3x' : 'xx';
  print('branch($a, $b) -> $c');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  report('hi');
  report(null);
  print('${calcRows(3, 6)}');
  int t4;
  try {
    t4 = countBelow('abc');
  } on temper.ParseException {
    t4 = -1;
  }
  print('$t4');
  int t5;
  try {
    t5 = firstOver(1);
  } on Missing {
    t5 = -1;
  }
  final string5 = '$t5 ';
  int? t6;
  try {
    t6 = firstOver(1);
  } on Missing {
    t6 = null;
  }
  print('$string5${isNone(t6)}');
  print(viaOrElse(2));
  print(viaOrElse(12));
  final string2 = '${pick(true)} ';
  final String? subject = named(true);
  final value2 = '$string2${subject == null ? '-' : subject} ';
  final String? subject2 = named(false);
  print('$value2${subject2 == null ? 'null' : subject2}');
  int t7;
  try {
    t7 = half(4);
  } on Missing {
    t7 = -1;
  }
  final string4 = '$t7 ';
  int t8;
  try {
    t8 = half(3);
  } on Missing {
    t8 = -1;
  }
  final string3 = '$string4$t8 ';
  int t9;
  try {
    t9 = half(-2);
  } on Missing {
    t9 = -1;
  }
  print('$string3$t9');
  print('${chosen(true)} ${shout('hey')}');
  branch(0, 2);
  branch(2, 0);
}
