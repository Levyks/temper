// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

void put(List<int> builder, int i, int value) {
  temper.listSet(builder, i, value);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final builder = <int>[];
  builder.add(1);
  builder.add(2);
  put(builder, 1, 5);
  print(temper.listJoin(builder, ', ', (int n) => '$n'));
  print('before');
  put(builder, -1, 0);
  print('not reached');
}
