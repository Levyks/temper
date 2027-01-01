// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:core' as core;
import 'dart:core';

import 'mine.dart' as mine;

int bump(int console) => (console + 1).toSigned(32);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('${mine.summary()}');
  final core.String s = 'core\'s string';
  print(s);
  final core.List<int> xs = const <int>[1, 2];
  print('${xs.length}');
  print('${bump(5)}');
}
