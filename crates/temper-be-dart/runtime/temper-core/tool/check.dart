// The runtime's own checks, which the backend's tests run on the VM and
// compiled to JavaScript: `dart run tool/check.dart`.
import 'dart:typed_data';

import 'package:temper_core/temper_core.dart';

var _failures = 0;

void check(String what, Object? got, Object? want) {
  if ('$got' != '$want') {
    _failures++;
    print('$what: $got, not $want');
  }
}

String panics(void Function() f) {
  try {
    f();
  } on Panic catch (e) {
    return e.message;
  }
  return 'no panic';
}

void numbers() {
  check('mul', int32Mul(123456789, 987654321), -67153019);
  check('mul negative', int32Mul(-2147483648, -1), -2147483648);
  check('mul largest', int32Mul(2147483647, 2147483647), 1);
  check('mul high', int32Mul(-65537, 65537), -131073);
  check('div', int32Div(-2147483648, -1), -2147483648);
  check('div zero', panics(() => int32Div(1, 0)), 'division by zero');
  check('mod', intMod(-7, 3), -1);
  // Every small case against what the definitions say, by division.
  final samples = [0, 1, -1, 2, -2, 5, 255, -256, 65535, 4294967295];
  samples.addAll([4294967296, -4294967296, -4294967295, 1099511627776]);
  for (final a in samples) {
    check('not $a', int64Not(a), -a - 1);
    for (final b in samples) {
      // a + b = (a ^ b) + 2 (a & b), and a | b = (a ^ b) + (a & b).
      final and = int64And(a, b);
      final xor = int64Xor(a, b);
      check('xor and and $a $b', xor + 2 * and, a + b);
      check('or $a $b', int64Or(a, b), xor + and);
    }
    for (var n = 0; n < 12; n++) {
      final power = 1 << n;
      check('shl $a $n', int64Shl(a, n), a * power);
      check('shr $a $n', int64Shr(a, n + 64), (a / power).floor());
      if (a >= 0) check('ushr $a $n', int64UShr(a, n), a ~/ power);
    }
  }
  check('shl far', int64Shl(3, 40), 3298534883328);
  check('ushr', int64UShr(-1, 32), 4294967295);
  check('ushr', int64UShr(-256, 20), 17592186044415);
  check('float', float64ToString(1e21), '1.0e+21');
  check('float', float64ToString(-0.0), '-0.0');
  check('float', float64ToString(1.5e-7), '1.5e-7');
  check('float', float64ToString(3.0), '3.0');
  check('round', float64ToString(float64Round(2.5)), '2.0');
  check('round', float64ToString(float64Round(-3.5)), '-4.0');
  check('round', float64ToString(float64Round(-0.2)), '-0.0');
  check('round', float64Round(0.49999999999999994) == 0.0, true);
  for (var n = -300; n <= 300; n++) {
    final x = double.parse('1e$n');
    check('log10 1e$n', float64Log10(x) == n, true);
  }
  check('log1p', float64Log1p(1e-20) == 1e-20, true);
  check('expm1', float64Expm1(1e-20) == 1e-20, true);
  check('expm1', float64Expm1(-800.0) == -1.0, true);
  check('sinh', float64Sinh(710.0).isFinite, true);
  check('cosh', float64Cosh(-710.0).isFinite, true);
  check('tanh', float64Tanh(double.infinity) == 1.0, true);
  check('sinh', float64Sinh(double.negativeInfinity), '-Infinity');
  check('bits', float64FromBits(float64ToBits(1.0)) == 1.0, true);
  check('bits32', float64ToFloat32Bits(1.0), 1065353216);
}

void strings() {
  const s = 'a\u{1F310}b';
  check('get', stringGet(s, 1), 0x1F310);
  check('next', stringNext(s, 1), 3);
  check('prev', stringPrev(s, 3), 1);
  check('count', stringCountBetween(s, 0, s.length), 3);
  check('atLeast', stringHasAtLeast(s, 0, s.length, 3), true);
  check('atLeast', stringHasAtLeast(s, 0, s.length, 4), false);
  check('compare', compareStrings('\u{1F310}', '\uFFFF'), 1);
  check('compare', compareStrings('a', 'ab'), -1);
  check('split', stringSplit(s, '').length, 3);
  check('step', stringStep(s, 0, 9), 4);
  check('past the end', panics(() => stringGet('ab', 2)),
      'index 2 out of bounds for length 2');
  for (final bad in ['', ' ', '0x10', '1_0', '2147483648', '1.0', '--1']) {
    try {
      check('toInt32 "$bad"', stringToInt32(bad), 'an error');
    } on ParseException catch (e) {
      check('toInt32 "$bad"', e.message, 'invalid Int32');
    }
  }
  check('toInt32', stringToInt32(' -7f ', 16), -127);
}

void bytes() {
  check('bom', stringFromUtf8(bytesFromHex('efbbbfefbbbf61')).length, 3);
  check('lossy', stringFromUtf8Lossy(bytesFromHex('f09f8c')).length, 1);
  check('lossy', stringFromUtf8Lossy(bytesFromHex('eda080')).length, 3);
  for (final bad in ['ff', 'c080', 'eda080', 'f4908080', 'f09f8c']) {
    try {
      check('utf8 $bad', stringFromUtf8(bytesFromHex(bad)), 'an error');
    } on InvalidUtf8 {
      // As it should.
    }
  }
  final b = BytesBuilder();
  for (var i = 0; i < 10; i++) {
    b.appendI64Le(-2 - i);
  }
  b.setI64Be(8, 0x1122334455667);
  final made = b.toBytes();
  check('i64', bytesGetI64Le(made, 0), -2);
  check('i64', bytesGetI64Be(made, 8), 0x1122334455667);
  check('u8', bytesGetU8(made, 8), 0);
  check('slice', bytesSlice(made, -5, 1000).length, 80);
  check('slice', bytesSlice(made, 9, 3).length, 0);
  final part = Uint8List.sublistView(made, 9);
  check('a part', bytesGetU16Be(part, 0), 0x0112);
  check('outside', panics(() => bytesGetU32Be(made, 78)),
      'index 80 out of bounds for length 80');
  check('outside', panics(() => bytesGetU8(made, -1)),
      'index -1 out of bounds for length 80');
  check(
      'range', panics(() => b.appendU8(256)), 'value 256 out of range for u8');
}

void collections() {
  final items = [for (var i = 0; i < 1000; i++) MapEntry(i * 7919 % 13, i)];
  final sorted = listSorted(items, (a, b) => a.key - b.key);
  for (var i = 1; i < sorted.length; i++) {
    final (a, b) = (sorted[i - 1], sorted[i]);
    if (a.key > b.key || (a.key == b.key && a.value > b.value)) {
      check('a stable sort at $i', false, true);
    }
  }
  final list = [1, 2, 3, 4];
  check('splice', listSplice(list, 1, 2, [9, 9, 9]), '[2, 3]');
  check('splice', list, '[1, 9, 9, 9, 4]');
  check('splice', listSplice(list, -3, null, list), '[1, 9, 9, 9, 4]');
  check('splice', list, '[1, 9, 9, 9, 4]');
  listReverse(list);
  check('reverse', list, '[4, 9, 9, 9, 1]');
  final bits = BitVector(0);
  bits[1000] = true;
  check('bit', bits[1000] && !bits[999] && !bits[-1] && !bits[5000], true);
}

void main() {
  numbers();
  strings();
  bytes();
  collections();
  print(_failures == 0 ? 'ok' : '$_failures failures');
}
