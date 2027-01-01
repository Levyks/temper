// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

String same(bool a, bool b) =>
    '${a == b} ${a != b} ${temper.compareBools(a, b)}';

int quot(int a, int b) => temper.int32Div(a, b);

int rem(int a, int b) => temper.intMod(a, b);

String words(String a, String b) {
  if (temper.compareStrings(a, b) < 0) {
    return '$a < $b';
  }
  if (temper.compareStrings(a, b) <= 0) {
    return '$a == $b';
  } else {
    return '$a > $b';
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
  final one = 1;
  final int big = temper.int32Mul(2147483647, one);
  final int small = temper.int32Mul(-2147483648, one);
  print(
    '${(big + 1).toSigned(32)} ${(small - 1).toSigned(32)} ${temper.int32Mul(big, 4)} ${(-small).toSigned(32)}',
  );
  print(
    '${(temper.int32Mul(-7, one) >> 1).toSigned(32)} ${(temper.int32Mul(-7, one).toUnsigned(32) >> 28).toSigned(32)} ${(one << 1).toSigned(32)} ${(~one).toSigned(32)} ${5 & 3} ${(5 | 3).toSigned(32)} ${(5 ^ 3).toSigned(32)}',
  );
  print('${3.compareTo(5)} ${temper.compareStrings('b', 'a')}');
  print('${same(true, true)} ${same(true, false)} ${same(false, true)}');
  print('${quot(-7, 2)} ${rem(-7, 2)} ${quot(small, -1)}');
  print(words('apple', 'banana'));
  print(words('pear', 'pear'));
  print(words('zoo', 'yak'));
  print('${words('a', 'b') == 'a < b'}');
  var n = 0;
  var odd = 0;
  do {
    n = (n + 1).toSigned(32);
    if (n.remainder(2) != 0) {
      odd = (odd + n).toSigned(32);
    }
  } while (n < 9);
  print('odd $odd');
  var found = -1;
  var i = 0;
  while (i < 5 && found < 0) {
    var j = 0;
    while (j < 5) {
      if (temper.int32Mul(i, j) == 6) {
        found = (temper.int32Mul(i, 10) + j).toSigned(32);
        break;
      }
      j = (j + 1).toSigned(32);
    }
    i = (i + 1).toSigned(32);
  }
  print('found $found');
  final empty = '';
  final x = 'x';
  print('${empty.isEmpty && !x.isEmpty}');
}
