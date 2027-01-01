// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

bool gt(double a, double b) => a.compareTo(b) > 0;

bool lt(double a, double b) => a.compareTo(b) < 0;

bool eq(double a, double b) => a.compareTo(b) == 0;

bool neq(double a, double b) => a.compareTo(b) != 0;

double add(double a, double b) => a + b;

void checkParse(String string) {
  String converted;
  try {
    converted = temper.float64ToString(temper.stringToFloat64(string));
  } on temper.ParseException {
    converted = 'failed';
  }
  print('Parse $string -> $converted');
}

void checkTiny(String string) {
  String positive;
  try {
    positive = '${temper.stringToFloat64(string).compareTo(0.0) > 0}';
  } on temper.ParseException {
    positive = 'failed';
  }
  print('Parse $string > 0 -> $positive');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final negativeZero = -0.0;
  var zero = 0.0;
  var one = 1.0;
  var two = 2.0;
  var three = 3.0;
  if (gt(one, zero)) {
    print('greater than');
  }
  if (lt(zero, one)) {
    print('less than');
  }
  if (eq(zero, one)) {
    print('equality is wrong');
  }
  if (neq(zero, one)) {
    print('inequality');
  }
  print(temper.float64ToString(zero));
  if (neq(negativeZero, zero)) {
    print('zeroes not equal');
  }
  if (lt(negativeZero, zero)) {
    print('negZero < zero');
  }
  if ((zero - zero).compareTo(zero) == 0) {
    print('zero subtraction');
  }
  if ((zero + zero).compareTo(zero) == 0) {
    print('zero addition');
  }
  if ((negativeZero - zero).compareTo(negativeZero) == 0) {
    print('negative zero minus zero is negative');
  }
  if ((negativeZero + zero).compareTo(zero) == 0) {
    print('negative zero plus zero is positive');
  }
  if ((zero - negativeZero).compareTo(zero) == 0) {
    print('zero minus negative zero is zero');
  }
  if ((zero + negativeZero).compareTo(zero) == 0) {
    print('zero plus negative zero is zero');
  }
  if ((negativeZero - negativeZero).compareTo(zero) == 0) {
    print('negative zero minus negative zero is zero');
  }
  if ((negativeZero + negativeZero).compareTo(negativeZero) == 0) {
    print('negative zero plus negative zero is negative zero');
  }
  print(temper.float64ToString(negativeZero));
  double third = one / three;
  double half = one / two;
  double twoThirds = two / three;
  if (gt(third, half)) {
    print('oops third > half');
  }
  if (gt(half, twoThirds)) {
    print('oops half > twoThirds');
  }
  if (neq(third * two, twoThirds)) {
    print('misaligned multiplication');
  }
  if (neq(add(third, twoThirds), one)) {
    print('doesn\'t add back up');
  }
  print(temper.float64ToString(half));
  print(temper.float64ToString(temper.float64Pow(4.0, -half)));
  print(temper.float64ToString(third));
  print(temper.float64ToString(twoThirds));
  print(temper.float64ToString(one));
  final double almostBig = 1e25 * one;
  print(temper.float64ToString(almostBig));
  double big = 99999999999999.0 * 999999999999.0;
  print(temper.float64ToString(big));
  double bigger = big * big * big * big * big * big * big * big;
  print(temper.float64ToString(bigger));
  final double middling = -1500.0 * one;
  print(
    '${temper.float64ToString(middling)} ${temper.float64ToString(1000000.0 * one)} ${temper.float64ToString(9999999.0 * one)} ${temper.float64ToString(0.001 * one)}',
  );
  print(
    '${temper.float64ToString(1e21 * one)} ${temper.float64ToString(1.5e-10 * one)} ${temper.float64ToString(2e23 * one)}',
  );
  double biggest = bigger * bigger * bigger * bigger * bigger * bigger;
  print('biggest ${temper.float64ToString(biggest)}');
  double tiniest = one / biggest;
  print('tiniest ${temper.float64ToString(tiniest)}');
  double negativeInfinity = biggest * -1.0;
  print('negative infinity ${temper.float64ToString(negativeInfinity)}');
  double infinity = double.infinity;
  print(temper.float64ToString(infinity));
  print('processed an infinity');
  double nan = double.nan;
  print(temper.float64ToString(nan));
  if (nan.compareTo(infinity) > 0) {
    print('NaN is biggest');
  } else {
    print('Infinity is biggest');
  }
  print('NaN == NaN? ${nan.compareTo(double.nan) == 0}');
  print(
    'Int to float: ${temper.float64ToString(temper.float64ToInt32Unsafe(two).toDouble())}',
  );
  print('Positive to int: ${temper.float64ToInt32Unsafe(4.9 * one)}');
  print('Negative to int: ${temper.float64ToInt32Unsafe(-4.9 * one)}');
  String t1;
  try {
    t1 = '${temper.float64ToInt32(infinity)}';
  } on temper.ParseException {
    t1 = 'no';
  }
  print('Infinity to int: $t1');
  String t2;
  try {
    t2 = '${temper.float64ToInt32(double.nan)}';
  } on temper.ParseException {
    t2 = 'no';
  }
  print('NaN to int: $t2');
  final int oneInt64 = temper.float64ToInt64Unsafe(one);
  final int notSoBig = 2147483647 * oneInt64;
  final int notSoSmall = -2147483648 * oneInt64;
  final int slightlyBigger =
      temper.float64ToInt64Unsafe(notSoBig.toDouble() + 1.5);
  final int slightlySmaller =
      temper.float64ToInt64Unsafe(notSoSmall.toDouble() - 1.5);
  final int tooBigForFloat64 = 9007199254740992 * oneInt64;
  final double okToConvert64 = (tooBigForFloat64 - 1).toDouble();
  final double sneakyBig = okToConvert64 + 1.0;
  print('Bigger to Int64: $slightlyBigger');
  print('Smaller to Int64: $slightlySmaller');
  print('Barely ok to Int64: ${temper.float64ToInt64Unsafe(okToConvert64)}');
  String t3;
  try {
    t3 = '${temper.float64ToInt64(sneakyBig)}';
  } on temper.ParseException {
    t3 = 'no';
  }
  print('Sneaky big to Int64: $t3');
  String t4;
  try {
    t4 = temper.float64ToString(temper.int64ToFloat64(tooBigForFloat64));
  } on temper.ParseException {
    t4 = 'no';
  }
  print('Too big Int64 to Float64: $t4');
  String t5;
  try {
    t5 = '${temper.float64ToInt64(infinity)}';
  } on temper.ParseException {
    t5 = 'no';
  }
  print('Infinity to Int64: $t5');
  String t6;
  try {
    t6 = '${temper.float64ToInt64(double.nan)}';
  } on temper.ParseException {
    t6 = 'no';
  }
  print('NaN to Int64: $t6');
  checkParse('-1.5');
  checkParse('-0');
  checkParse('2.0');
  checkParse('2');
  checkParse(' 2 ');
  checkParse('5e-1');
  checkParse('NaN');
  checkParse('-Infinity');
  checkTiny('2.225e-308');
  checkTiny('5e-324');
  checkParse('1e-400');
  checkParse('-1e-400');
  checkParse('2.');
  checkParse('.2');
  checkParse('2.0.0');
  checkParse('-inf');
  checkParse('totally');
}
