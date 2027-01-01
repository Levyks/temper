// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:collection' as collection;

import 'package:temper_core/temper_core.dart' as temper;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final queue = collection.Queue<String>();
  queue.add('a');
  print(temper.queueRemoveFirst(queue));
  print('before');
  print(temper.queueRemoveFirst(queue));
  print('not reached');
}
