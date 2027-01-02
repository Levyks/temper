// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

double float64FromFloat32Bits(int bits) {
  final int exponent = (bits >> 23).toSigned(32) & 255;
  final double fraction = (bits & 8388607).toDouble();
  double magnitude = double.infinity;
  if (exponent == 255 && fraction.compareTo(0.0) != 0) {
    return double.nan;
  }
  if (exponent != 255) {
    final p1 = 2.0;
    final double p2 = p1 * p1;
    final double p4 = p2 * p2;
    final double p8 = p4 * p4;
    final double p16 = p8 * p8;
    final double p32 = p16 * p16;
    final double p64 = p32 * p32;
    final double p128 = p64 * p64;
    final h1 = 0.5;
    final double h4 = h1 * h1 * h1 * h1;
    final double h16 = h4 * h4 * h4 * h4;
    final double h128 = h16 * h16 * h16 * h16 * h16 * h16 * h16 * h16;
    int scale = exponent;
    magnitude = fraction;
    if (exponent != 0) {
      magnitude = fraction + p16 * p4 * p2 * p1;
      scale = (scale - 1).toSigned(32);
    }
    magnitude = magnitude * (h128 * h16 * h4 * h1);
    if (scale >= 128) {
      magnitude = magnitude * p128;
      scale = (scale - 128).toSigned(32);
    }
    if (scale >= 64) {
      magnitude = magnitude * p64;
      scale = (scale - 64).toSigned(32);
    }
    if (scale >= 32) {
      magnitude = magnitude * p32;
      scale = (scale - 32).toSigned(32);
    }
    if (scale >= 16) {
      magnitude = magnitude * p16;
      scale = (scale - 16).toSigned(32);
    }
    if (scale >= 8) {
      magnitude = magnitude * p8;
      scale = (scale - 8).toSigned(32);
    }
    if (scale >= 4) {
      magnitude = magnitude * p4;
      scale = (scale - 4).toSigned(32);
    }
    if (scale >= 2) {
      magnitude = magnitude * p2;
      scale = (scale - 2).toSigned(32);
    }
    if (scale >= 1) {
      magnitude = magnitude * p1;
    }
  }
  if (bits < 0) {
    return -magnitude;
  } else {
    return magnitude;
  }
}

int float64ToFloat32Bits(double float64) {
  if (float64.compareTo(double.nan) == 0) {
    return 2143289344;
  }
  var sign = 0;
  double a = float64;
  if (a.compareTo(0.0) < 0) {
    sign = (-2147483647 - 1).toSigned(32);
    a = -a;
  }
  final p1 = 2.0;
  final double p2 = p1 * p1;
  final double p4 = p2 * p2;
  final double p8 = p4 * p4;
  final double p16 = p8 * p8;
  final double p32 = p16 * p16;
  final double p64 = p32 * p32;
  final double p128 = p64 * p64;
  if (a.compareTo(p128) >= 0) {
    return (sign | 2139095040).toSigned(32);
  }
  final double whole = p32 * p16 * p4;
  if ((a * p128).compareTo(p2) < 0) {
    final double units = a * p128 * p16 * p4 * p1;
    return (sign | temper.float64ToInt32Unsafe(units + whole - whole)).toSigned(32);
  }
  final h1 = 0.5;
  final double h2 = h1 * h1;
  final double h4 = h2 * h2;
  final double h8 = h4 * h4;
  final double h16 = h8 * h8;
  final double h32 = h16 * h16;
  final double h64 = h32 * h32;
  final double h128 = h64 * h64;
  double m = a * p128 * h2;
  var exponent = -126.0;
  if (m.compareTo(p128) >= 0) {
    m = m * h128;
    exponent = exponent + 128.0;
  }
  if (m.compareTo(p64) >= 0) {
    m = m * h64;
    exponent = exponent + 64.0;
  }
  if (m.compareTo(p32) >= 0) {
    m = m * h32;
    exponent = exponent + 32.0;
  }
  if (m.compareTo(p16) >= 0) {
    m = m * h16;
    exponent = exponent + 16.0;
  }
  if (m.compareTo(p8) >= 0) {
    m = m * h8;
    exponent = exponent + 8.0;
  }
  if (m.compareTo(p4) >= 0) {
    m = m * h4;
    exponent = exponent + 4.0;
  }
  if (m.compareTo(p2) >= 0) {
    m = m * h2;
    exponent = exponent + 2.0;
  }
  if (m.compareTo(p1) >= 0) {
    m = m * h1;
    exponent = exponent + 1.0;
  }
  final double unit = p16 * p4 * p2 * p1;
  final double significand = m * unit + whole - whole;
  return (sign | temper.float64ToInt32Unsafe(
    (exponent + 126.0) * unit + significand,
  )).toSigned(32);
}

double float64RoundToFloat32(double float64) =>
    float64FromFloat32Bits(float64ToFloat32Bits(float64));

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
  final double read32 = float64FromFloat32Bits(1051372203);
  final double rounded32 = float64RoundToFloat32(0.3333333333333333);
  print('${bitsHex(read32)} ${bitsHex(rounded32)}');
  print(bitsHex(nan));
  print(
    '${4294967295.toDouble().compareTo(4294967295.0) == 0} ${4294967295.toSigned(32)}',
  );
  print(
    '${temper.listReduceFromIndex(digits, 0, -1, (int s, int n) => (s + 1).toSigned(32))}',
  );
}
