// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class Counter {
  int _count;

  Counter() : _count = 0;

  void add(int i) {
    _count = (_count + i).toSigned(32);
  }

  int total() => (_count + 1000).toSigned(32);
}

final class Doubler {
  int twice(int i) => (temper.int32Mul(i, 2) + 1000).toSigned(32);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final counter = Counter();
  counter.add(2);
  counter.add(3);
  print('counter.total(): ${counter.total()}');
  print('new Doubler().twice(5): ${Doubler().twice(5)}');
}
