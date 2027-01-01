// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

List<int> foo() => temper.listOf(<int>[(21 + 21).toSigned(32), 42]);

late final int _magicNumber;

int get magicNumber {
  $init();
  return _magicNumber;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  int a = temper.listGet(foo(), 0);
  _magicNumber = a;
}
