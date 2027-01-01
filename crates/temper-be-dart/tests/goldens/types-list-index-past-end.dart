// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

String at(List<String> listed, int i) => temper.listGet(listed, i);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<String> letters = const <String>['a', 'b', 'c'];
  print(at(letters, 2));
  print('before');
  print(at(letters, 3));
  print('not reached');
}
