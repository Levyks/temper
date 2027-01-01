// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int twice(int n) {
  $init();
  return temper.int32Mul(n, 2);
}

typedef Step = int Function(int n);

int stepped(Step f, int n) => f(n);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('init ${stepped(twice, 1)}');
}
