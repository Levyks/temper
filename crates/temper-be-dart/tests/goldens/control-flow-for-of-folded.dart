// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int total(List<int> xs) {
  var t = 0;
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final int x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    t = (t + x).toSigned(32);
  }
  return t;
}

int totalForEach(List<int> xs) {
  var t = 0;
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final int x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    t = (t + x).toSigned(32);
  }
  return t;
}

int totalFiltered(List<int> xs) {
  var t = 0;
  temper.listFilter(xs, (int x) {
    t = (t + x).toSigned(32);
    return true;
  });
  return t;
}

int totalNested(List<List<int>> xss) {
  var t = 0;
  final int length = xss.length;
  var i = 0;
  while (i < length) {
    final List<int> xs = temper.listGet(xss, i);
    i = (i + 1).toSigned(32);
    final int length2 = xs.length;
    var i2 = 0;
    while (i2 < length2) {
      final int x = temper.listGet(xs, i2);
      i2 = (i2 + 1).toSigned(32);
      t = (t + x).toSigned(32);
    }
  }
  return t;
}

int firstOver(List<int> xs, int n) {
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final int x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    if (x > n) {
      return x;
    }
  }
  return -1;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('total ${total(const <int>[1, 2, 3])}');
  print('forEach ${totalForEach(const <int>[1, 2, 3])}');
  print('filter ${totalFiltered(const <int>[1, 2, 3])}');
  print(
    'nested ${totalNested(const <List<int>>[<int>[1, 2], <int>[3], <int>[]])}',
  );
  print(
    'firstOver ${firstOver(const <int>[1, 2, 3], 1)} ${firstOver(const <int>[1, 2, 3], 5)}',
  );
}
