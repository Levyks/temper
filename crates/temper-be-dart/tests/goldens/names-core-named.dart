// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:core' as core3;
import 'dart:core';

import 'package:temper_core/temper_core.dart' as temper;

import 'core.dart' as core2;

final class String {
  final int n;

  const String(this.n);
}

int twice(int core) => temper.int32Mul(core, 2);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final core3.String core = core2.greet('a module named core');
  print(core);
  print('shares ${core2.share(7, 2)} ${core2.share(1, 0)}');
  var builtins = 1;
  builtins = (builtins + 1).toSigned(32);
  print('builtins is $builtins');
  final core3.String s = 'core\'s String';
  final mine = String(3);
  print('$s, and mine holds ${mine.n}');
  print('${twice(21)}');
}
