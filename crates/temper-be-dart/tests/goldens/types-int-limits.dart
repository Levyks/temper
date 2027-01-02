// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

void checkParse32(String string) {
  String converted;
  try {
    converted = '${temper.stringToInt32(string, 16)}';
  } on temper.ParseException {
    converted = 'failed';
  }
  print('Parse $string -> $converted');
}

void checkParse64(String string) {
  String converted;
  try {
    converted = '${temper.stringToInt64(string, 16)}';
  } on temper.ParseException {
    converted = 'failed';
  }
  print('Parse $string -> $converted');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('Int32');
  var one = 1;
  final int big = temper.int32Mul(2147483647, one);
  final int small = temper.int32Mul(-2147483648, one);
  print('$big + 1 == ${(big + 1).toSigned(32)}');
  print('$small - 1 == ${(small - 1).toSigned(32)}');
  print('$big * 4 == ${temper.int32Mul(big, 4)}');
  print('$small * 4 == ${temper.int32Mul(small, 4)}');
  print(
    '${(small + 1).toSigned(32)} * 4 == ${temper.int32Mul((small + 1).toSigned(32), 4)}',
  );
  print(
    '${(small + 1).toSigned(32)} * $big == ${temper.int32Mul((small + 1).toSigned(32), big)}',
  );
  print('$small / -1 == ${(small ~/ -1).toSigned(32)}');
  print('$small % -1 == ${temper.intMod(small, -1)}');
  print('-($small) == ${(-small).toSigned(32)}');
  final int three = temper.int32Mul(3, one);
  final int five = temper.int32Mul(5, one);
  print('$five / $three == ${temper.int32Div(five, three)}');
  print('$five / -$three == ${temper.int32Div(five, (-three).toSigned(32))}');
  print('-$five / $three == ${temper.int32Div((-five).toSigned(32), three)}');
  print(
    '-$five / -$three == ${temper.int32Div((-five).toSigned(32), (-three).toSigned(32))}',
  );
  print('$five % $three == ${temper.intMod(five, three)}');
  print('$five % -$three == ${temper.intMod(five, (-three).toSigned(32))}');
  print('-$five % $three == ${temper.intMod((-five).toSigned(32), three)}');
  print(
    '-$five % -$three == ${temper.intMod((-five).toSigned(32), (-three).toSigned(32))}',
  );
  print('Int64');
  final int notSoBig = big;
  final int notSoSmall = small;
  print('$notSoBig + 1 == ${notSoBig + 1}');
  print('$notSoSmall - 1 == ${notSoSmall - 1}');
  final int big64 = temper.int64(2147483647, 4294967295) * one;
  final int small64 = temper.int64(-2147483648, 0) * one;
  print('$big64 + 1 == ${big64 + 1}');
  print('$small64 - 1 == ${small64 - 1}');
  print('$small64 / -1 == ${small64 ~/ -1}');
  print('$small64 % -1 == ${temper.intMod(small64, -1)}');
  print('-($small64) == ${-small64}');
  final int three64 = three;
  final int five64 = five;
  print('$five64 / $three64 == ${temper.int64Div(five64, three64)}');
  print('$five64 / -$three64 == ${temper.int64Div(five64, -three64)}');
  print('-$five64 / $three64 == ${temper.int64Div(-five64, three64)}');
  print('-$five64 / -$three64 == ${temper.int64Div(-five64, -three64)}');
  print('$five64 % $three64 == ${temper.intMod(five64, three64)}');
  print('$five64 % -$three64 == ${temper.intMod(five64, -three64)}');
  print('-$five64 % $three64 == ${temper.intMod(-five64, three64)}');
  print('-$five64 % -$three64 == ${temper.intMod(-five64, -three64)}');
  checkParse32('7FFFFFFF');
  checkParse32('-80000000');
  checkParse32('80000000');
  checkParse32('-80000001');
  print('Not so big: ${notSoBig.toSigned(32)}');
  String t1;
  try {
    t1 = '${temper.int64ToInt32(big64)}';
  } on temper.ParseException {
    t1 = 'no';
  }
  print('Actually big: $t1');
  checkParse64('7FFFFFFFFFFFFFFF');
  checkParse64('-8000000000000000');
  checkParse64('8000000000000000');
  checkParse64('-8000000000000001');
  print('${math.min<int>(small64, big64)} < ${math.max<int>(small64, big64)}');
}
