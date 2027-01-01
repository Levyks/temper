// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

void yay() {
  print('yay');
}

void meh() {
  print('meh');
}

void boo() {
  print('boo');
}

sealed class Problem extends temper.TemperException {}

final class Oops extends Problem {
  @override
  String get message => 'oops';
}

/// Throws a [Oops].
int f(int x) => x;

/// Throws a [Oops].
int g(int x) => x;

/// Throws a [Oops].
int i(int x) => x;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('Checkpoint 0');
  int a;
  temper.panic();
}
