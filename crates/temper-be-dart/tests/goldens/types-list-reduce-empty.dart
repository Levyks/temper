// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int sum(List<int> values) =>
    temper.listReduce(values, (int a, int b) => (a + b).toSigned(32));

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('${sum(const <int>[1, 2, 3])}');
  print('before');
  print('${sum(const <int>[])}');
  print('not reached');
}
