// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import 'exporter.dart' as exporter;

int timesMagic(int n) {
  $init();
  return temper.int32Mul(n, exporter.magicNumber);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  exporter.$init();
  var a = 1;
  final int c = timesMagic(a);
  print('number = $c');
}
