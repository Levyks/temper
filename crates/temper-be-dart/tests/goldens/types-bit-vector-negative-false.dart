// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final v = temper.BitVector(2);
  v[5] = false;
  print('v[5]=${v[5]}');
  print('before');
  v[-1] = false;
  print('not reached');
}
