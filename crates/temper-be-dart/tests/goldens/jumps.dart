// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int search(int n) {
  var found = -1;
  var i = 0;
  outer:
  while (i < n) {
    var j = 0;
    while (true) {
      if (j >= n) {
        break;
      }
      if (temper.int32Mul(i, j) == 6) {
        found = (temper.int32Mul(i, 10) + j).toSigned(32);
        break outer;
      }
      j = (j + 1).toSigned(32);
    }
    i = (i + 1).toSigned(32);
  }
  return found;
}

int odds(int n) {
  var k = 0;
  var sum = 0;
  do {
    k = (k + 1).toSigned(32);
    if (k & 1 == 0) {
      continue;
    }
    sum = (sum + k).toSigned(32);
  } while (k < n);
  return sum;
}

int tally() {
  var total = 0;
  var i = 0;
  scan:
  while (true) {
    i = (i + 1).toSigned(32);
    switch (i) {
      case 1:
      case 2:
        continue;
      case 6:
        break scan;
      default:
        final int step = (i + 100).toSigned(32);
        total = (total + step).toSigned(32);
    }
  }
  return total;
}

int pick(int n) {
  var r = 0;
  switch (n) {
    case 1:
      final c = 3;
      print('$c');
      r = c;
    case 2:
      final c = 4;
      print('$c');
      r = c;
  }
  return r;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('${search(5)}');
  print('${odds(9)}');
  print('${tally()}');
  final int sum = ((pick(1) + pick(2)).toSigned(32) + pick(3)).toSigned(32);
  print('$sum');
}
