// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import '_connected.dart' as connected;

export '_connected.dart' show Counter, Doubler;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final counter = connected.Counter();
  counter.add(2);
  counter.add(3);
  print('counter.total(): ${counter.total()}');
  print('new Doubler().twice(5): ${connected.Doubler().twice(5)}');
}
