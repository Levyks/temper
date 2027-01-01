import 'dart:math' as math;
import 'dart:typed_data';

import 'errors.dart';

/// Whether an `int` is a JavaScript number, as it is where Dart compiles
/// to JavaScript, exact only to 2^53. There, [int] holds an `Int32`
/// exactly, but an `Int64` only to 2^53.
const bool isJavaScript = identical(0, 0.0);

/// `a * b`, wrapped to 32 bits.
@pragma('vm:prefer-inline')
int int32Mul(int a, int b) {
  if (isJavaScript) {
    // By halves of `b`, as the whole product may not be exact.
    final high = (a * ((b >> 16) & 0xFFFF)) & 0xFFFF;
    return (a * (b & 0xFFFF) + high * 0x10000).toSigned(32);
  }
  return (a * b).toSigned(32);
}

/// `a / b`, truncated, wrapped to 32 bits; panics on a zero divisor.
@pragma('vm:prefer-inline')
int int32Div(int a, int b) {
  if (b == 0) panic('division by zero');
  return (a ~/ b).toSigned(32);
}

/// `a % b`, signed as [a]; panics on a zero divisor.
@pragma('vm:prefer-inline')
int intMod(int a, int b) {
  if (b == 0) panic('division by zero');
  return a.remainder(b);
}

/// `a / b`, truncated; panics on a zero divisor.
@pragma('vm:prefer-inline')
int int64Div(int a, int b) {
  if (b == 0) panic('division by zero');
  return a ~/ b;
}

/// Compares booleans, false before true.
int compareBools(bool a, bool b) => a == b ? 0 : (a ? 1 : -1);

/// An `Int64` from its high and low 32 bits, for a constant that
/// JavaScript's numbers can't hold.
int int64(int high, int low) => high * 0x100000000 + low;

// An `Int64`'s bits. Where Dart is JavaScript, whose bitwise operators
// take 32 bits and give them unsigned, these go by halves, so that they're
// exact as far as its numbers are.

int _high(int n) => (n / 0x100000000).floor();

int _join(int high, int low) =>
    high.toSigned(32) * 0x100000000 + low.toUnsigned(32);

@pragma('vm:prefer-inline')
int int64And(int a, int b) =>
    isJavaScript ? _join(_high(a) & _high(b), a & b) : a & b;

@pragma('vm:prefer-inline')
int int64Or(int a, int b) =>
    isJavaScript ? _join(_high(a) | _high(b), a | b) : a | b;

@pragma('vm:prefer-inline')
int int64Xor(int a, int b) =>
    isJavaScript ? _join(_high(a) ^ _high(b), a ^ b) : a ^ b;

@pragma('vm:prefer-inline')
int int64Not(int a) => isJavaScript ? -a - 1 : ~a;

/// `a << n`, for the low six bits of [n].
@pragma('vm:prefer-inline')
int int64Shl(int a, int n) {
  final by = n & 63;
  if (!isJavaScript) return a << by;
  if (by == 0) return a;
  final low = a.toUnsigned(32);
  if (by >= 32) return _join(low << (by - 32), 0);
  return _join((_high(a) << by) | (low >> (32 - by)), low << by);
}

/// `a >> n`, for the low six bits of [n].
@pragma('vm:prefer-inline')
int int64Shr(int a, int n) {
  final by = n & 63;
  return isJavaScript ? (a / math.pow(2, by)).floor() : a >> by;
}

/// `a >>> n`, for the low six bits of [n].
@pragma('vm:prefer-inline')
int int64UShr(int a, int n) {
  final by = n & 63;
  if (!isJavaScript) return a >>> by;
  if (a >= 0 || by == 0) return int64Shr(a, by);
  final high = _high(a).toUnsigned(32);
  if (by >= 32) return high >> (by - 32);
  final low = (high << (32 - by)) | (a.toUnsigned(32) >> by);
  return (high >> by) * 0x100000000 + low.toUnsigned(32);
}

/// An integer's digits in [radix], 2 through 36.
String intToString(int n, int radix) {
  if (radix < 2 || radix > 36) panic('radix not in 2 through 36');
  return n.toRadixString(radix);
}

/// An `Int64` as an `Int32`, if it's in range.
int int64ToInt32(int n) =>
    n == n.toSigned(32) ? n : throw ParseException('out of Int32 range');

const int _maxSafe = 0x1FFFFFFFFFFFFF;

/// An `Int64` as a `Float64`, if that's sure to be exact.
double int64ToFloat64(int n) => n >= -_maxSafe && n <= _maxSafe
    ? n.toDouble()
    : throw ParseException('not exact as Float64');

/// A `Float64`, truncated to an `Int32`, if it's in range.
int float64ToInt32(double x) => x > -2147483649.0 && x < 2147483648.0
    ? x.toInt()
    : throw ParseException('out of Int32 range');

/// A `Float64`, truncated to the nearest `Int32`, and 0 for NaN.
int float64ToInt32Unsafe(double x) =>
    x.isNaN ? 0 : x.clamp(-2147483648.0, 2147483647.0).toInt();

/// A `Float64`, truncated to an `Int64`, if that's sure to be exact.
int float64ToInt64(double x) =>
    x >= -9007199254740991.0 && x <= 9007199254740991.0
        ? x.toInt()
        : throw ParseException('out of Int64 range');

/// A `Float64`, truncated to the nearest `Int64`, and 0 for NaN.
int float64ToInt64Unsafe(double x) {
  if (x.isNaN) return 0;
  if (isJavaScript)
    return x.clamp(-9223372036854775808.0, 9223372036854775808.0).toInt();
  if (x >= 9223372036854775807.0) return int64Max;
  if (x <= -9223372036854775808.0) return int64Min;
  return x.toInt();
}

/// The largest and smallest `Int64`, which JavaScript's numbers round.
final int int64Max = isJavaScript
    ? double.parse('9223372036854775807').toInt()
    : int.parse('7fffffffffffffff', radix: 16);
final int int64Min = isJavaScript
    ? double.parse('-9223372036854775808').toInt()
    : int.parse('-8000000000000000', radix: 16);

/// A `Float64`'s text, always with a point: `1.0`, `1.0e+21`.
String float64ToString(double x) {
  final text = x.toString();
  if (!x.isFinite || text.contains('.')) return text;
  final e = text.indexOf('e');
  return e < 0 ? '$text.0' : '${text.substring(0, e)}.0${text.substring(e)}';
}

/// Whether two numbers are equal, or within a relative or absolute
/// tolerance of each other.
bool float64Near(double x, double y, [double? relTol, double? absTol]) {
  if (x.compareTo(y) == 0) return true;
  if (!x.isFinite || !y.isFinite) return false;
  final margin = math.max(
    math.max(x.abs(), y.abs()) * (relTol ?? 1e-9),
    absTol ?? 0.0,
  );
  return (x - y).abs() <= margin;
}

/// The nearest whole number, the even one of two as near.
double float64Round(double x) {
  // Every number this large is whole.
  if (!(x.abs() < 4503599627370496.0)) return x;
  final floor = x.floorToDouble();
  final part = x - floor;
  final up = part > 0.5 || (part == 0.5 && floor.remainder(2.0) != 0.0);
  final rounded = up ? floor + 1.0 : floor;
  // Keeping a zero's sign.
  return rounded == 0.0 && x.isNegative ? -0.0 : rounded;
}

double float64Log10(double x) {
  final log = math.log(x) / math.ln10;
  // A power of ten's is whole, which the division may miss by a rounding.
  final whole = log.isFinite ? log.roundToDouble() : log;
  return (log - whole).abs() <= 4.5e-16 * whole.abs() ? whole : log;
}

double float64Pow(double x, double y) => math.pow(x, y).toDouble();

double float64Log1p(double x) {
  final u = 1.0 + x;
  if (u == 1.0 || u == double.infinity) return x;
  return math.log(u) * x / (u - 1.0);
}

double float64Expm1(double x) {
  final u = math.exp(x);
  if (u == 1.0 || u == double.infinity) return u == 1.0 ? x : u;
  final less = u - 1.0;
  return less == -1.0 ? less : less * x / math.log(u);
}

double float64Cosh(double x) {
  final e = math.exp(x.abs() / 2.0);
  // By halves, as `exp(x)` overflows before `cosh(x)` does.
  return x.abs() > 709.0 ? 0.5 * e * e : (math.exp(x) + math.exp(-x)) / 2.0;
}

double float64Sinh(double x) {
  if (x.abs() > 709.0) {
    final e = math.exp(x.abs() / 2.0);
    return x.sign * (0.5 * e) * e;
  }
  final m = float64Expm1(x);
  return m == 0.0 ? x : (m + m / (m + 1.0)) / 2.0;
}

double float64Tanh(double x) {
  if (x.abs() > 22.0) return x.sign;
  final m = float64Expm1(2.0 * x);
  return m == 0.0 ? x : m / (m + 2.0);
}

final ByteData _bits = ByteData(8);

/// A `Float64`'s bits, one NaN for all.
int float64ToBits(double x) {
  if (x.isNaN) return 0x7FF80000 * 0x100000000;
  _bits.setFloat64(0, x);
  return readInt64(_bits, 0, Endian.big);
}

double float64FromBits(int bits) {
  writeInt64(_bits, 0, bits, Endian.big);
  return _bits.getFloat64(0);
}

/// The bits of the nearest 32-bit float, one NaN for all.
int float64ToFloat32Bits(double x) {
  if (x.isNaN) return 0x7FC00000;
  _bits.setFloat32(0, x);
  return _bits.getInt32(0);
}

double float64FromFloat32Bits(int bits) {
  _bits.setInt32(0, bits);
  return _bits.getFloat32(0);
}

/// The nearest 32-bit float.
double float64RoundToFloat32(double x) {
  if (x.isNaN) return x;
  _bits.setFloat32(0, x);
  return _bits.getFloat32(0);
}

/// Eight bytes as an `Int64`, by halves where Dart is JavaScript, whose
/// `ByteData` has no 64-bit integers.
@pragma('vm:prefer-inline')
int readInt64(ByteData from, int at, Endian endian) {
  if (isJavaScript) {
    final big = endian == Endian.big;
    final high = from.getInt32(big ? at : at + 4, endian);
    final low = from.getUint32(big ? at + 4 : at, endian);
    return high * 0x100000000 + low;
  }
  return from.getInt64(at, endian);
}

/// Writes an `Int64` as eight bytes, as [readInt64] reads it.
@pragma('vm:prefer-inline')
void writeInt64(ByteData to, int at, int value, Endian endian) {
  if (isJavaScript) {
    final big = endian == Endian.big;
    final high = (value / 0x100000000).floor();
    to.setInt32(big ? at : at + 4, high, endian);
    to.setUint32(big ? at + 4 : at, value - high * 0x100000000, endian);
    return;
  }
  to.setInt64(at, value, endian);
}
