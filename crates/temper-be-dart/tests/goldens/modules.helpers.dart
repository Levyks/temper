// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import 'helpers/deep.dart' as deep;

int twice(int x) {
  $init();
  return temper.int32Mul(x, 2);
}

int intDoubled(int x) {
  $init();
  return twice(x);
}

const int base = 10;
typedef Rule = int Function(int x);

int applied(Rule rule, int x) {
  $init();
  return rule(x);
}

Rule ruleOf(int k) {
  $init();
  return (int x) => (x + k).toSigned(32);
}

abstract mixin class Vessel {
  String get name;
}

abstract mixin class Tank implements Vessel {
  int get size;

  int get level;

  set level(int value);

  int drain();
}

int filled(Tank tank) {
  $init();
  tank.level = tank.size;
  return (tank.drain() + tank.level).toSigned(32);
}

late int _calls;

int get calls {
  $init();
  return _calls;
}

set calls(int value) {
  $init();
  _calls = value;
}

int bump() {
  $init();
  calls = (calls + 1).toSigned(32);
  return calls;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _calls = 0;
  print(deep.greet('helpers'));
}
