// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

final List<int> digits = const <int>[1, 2, 3];

int from(int index) {
  return temper.listReduceFromIndex(
    digits,
    100,
    index,
    (int s, int n) => (temper.int32Mul(s, 10) + n).toSigned(32),
  );
}

String bitsHex(double x) => temper.intToString(temper.float64ToBits(x), 16);

bool backFromBits(double x) =>
    temper.float64FromBits(temper.float64ToBits(x)).compareTo(x) == 0;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final one = 1;
  final int big = temper.int32Mul(2147483647, one);
  final int small = temper.int32Mul(-2147483648, one);
  print(
    '${(big + 1).toSigned(32)} ${(small - 1).toSigned(32)} ${(one + 1).toSigned(32)} ${(one - 1).toSigned(32)} ${(small + 1).toSigned(32)} ${(big - 1).toSigned(32)}',
  );
  final int one64 = one;
  final int big64 = temper.int64(2147483647, 4294967295) * one64;
  final int small64 = -big64 - one64;
  print('${big64 + 1} ${small64 - 1} ${one64 - 1}');
  print('${big64 * (one64 + one64)} ${small64 - one64} ${small64 * small64}');
  final int zero = (one - one).toSigned(32);
  print(
    '${big.sign} ${small.sign} ${zero.sign} ${one.sign} ${(zero - one).toSigned(32).sign} ${(small + 1).toSigned(32).sign}',
  );
  print('${from(0)} ${from(1)} ${from(3)} ${from(7)}');
  final double inf = 1e308 * 10.0;
  final double nan = inf - inf;
  final double ninf = 0.0 - inf;
  print(
    '${temper.float64Near(nan, nan)} ${temper.float64Near(inf, inf)} ${temper.float64Near(ninf, ninf)} ${temper.float64Near(nan, 1.0)} ${temper.float64Near(1.0, nan)}',
  );
  print(
    '${temper.float64Near(inf, 1.0)} ${temper.float64Near(inf, ninf)} ${temper.float64Near(inf, 1.0, 0.0, 0.0)} ${temper.float64Near(inf, inf, 0.0, 0.0)} ${temper.float64Near(inf, 1.0, 1.0, inf)} ${temper.float64Near(1.0, ninf, 1.0, inf)}',
  );
  print(
    '${temper.float64Near(1.0, 1.5, nan, 1.0)} ${temper.float64Near(1.0, 1.5, 1.0, nan)} ${temper.float64Near(1.0, 1.0, nan, nan)} ${temper.float64Near(-0.0, 0.0, 0.0, 0.0)}',
  );
  print(
    '${temper.float64Near(1.0, 1.0 + 1e-10)} ${temper.float64Near(1.0, 1.1)} ${temper.float64Near(1.0, 1.1, 0.2)} ${temper.float64Near(0.0, 1e-300, 1e-9, 1e-12)}',
  );
  print(
    '${math.max(nan, 1.0).compareTo(nan) == 0} ${math.max(1.0, nan).compareTo(nan) == 0} ${math.min(nan, 1.0).compareTo(nan) == 0} ${math.min(1.0, nan).compareTo(nan) == 0}',
  );
  final List<double> bitsOf =
      temper.listOf(<double>[1.5, -0.0, temper.float64Pow(2.0, -1074.0), inf]);
  print(temper.listJoin(bitsOf, ' ', (double x) => bitsHex(x)));
  print(temper.listJoin(bitsOf, ' ', (double x) => '${backFromBits(x)}'));
  final double read32 = temper.float64FromFloat32Bits(1051372203);
  final double rounded32 = temper.float64RoundToFloat32(0.3333333333333333);
  print('${bitsHex(read32)} ${bitsHex(rounded32)}');
  print(bitsHex(nan));
  print(
    '${4294967295.toDouble().compareTo(4294967295.0) == 0} ${4294967295.toSigned(32)}',
  );
  print(
    '${temper.listReduceFromIndex(digits, 0, -1, (int s, int n) => (s + 1).toSigned(32))}',
  );
}
