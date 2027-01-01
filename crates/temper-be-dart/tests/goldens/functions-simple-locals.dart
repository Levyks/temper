// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int callIt(int i, int Function(int item) f) => temper.int32Mul(3, f(i));

void enclose(int i) {
  final int result = callIt(2, (int j) => (i + j).toSigned(32));
  print('$result');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  enclose(1);
}
