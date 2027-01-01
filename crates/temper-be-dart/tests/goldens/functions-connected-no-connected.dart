// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import '_connected.dart' as connected;

int sumOf3(int a, int b, int c) => ((a + b).toSigned(32) + c).toSigned(32);

int sum(int i, int j, [int? bonus]) {
  $init();
  bonus ??= 0;
  return (sumOf3(i, j, bonus) + 1000).toSigned(32);
}

int length([String? string]) {
  $init();
  if (string == null) {
    return 999;
  } else {
    return (temper.stringCountBetween(string, 0, string.length) + 1000).toSigned(32);
  }
}

int twice(int i) {
  $init();
  return (temper.int32Mul(i, 2) + 1000).toSigned(32);
}

final class Hidden {
  final int i;

  const Hidden(this.i);
}

int prod(Hidden hidden, int j) => connected.prod(hidden, j);

final class Hider {
  final Hidden _hidden;

  Hider(int i) : _hidden = Hidden(i);

  int plus(int j) => sum(_hidden.i, j);

  int times(int j) => prod(_hidden, j);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('sum(1, 2): ${sum(1, 2)}');
  print(
    'length "" vs null vs (): ${length('')} vs ${length(null)} vs ${length()}',
  );
  print('twice(5): ${twice(5)}');
  final bool isConnected = sum(1, 2) == 3;
  if (isConnected) {
    print('prod(new Hidden(1), 2): ${prod(Hidden(1), 2)}');
  }
  final hider = Hider(3);
  print('new Hider(3).plus(4): ${hider.plus(4)}');
  if (isConnected) {
    print('new Hider(3).times(4): ${hider.times(4)}');
  }
}
