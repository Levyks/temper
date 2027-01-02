// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('1.min(3)');
  print('${math.min<int>(1, 3)}');
  print('3.min(1)');
  print('${math.min<int>(3, 1)}');
  print('1.max(3)');
  print('${math.max<int>(1, 3)}');
  print('3.max(1)');
  print('${math.max<int>(3, 1)}');
}
