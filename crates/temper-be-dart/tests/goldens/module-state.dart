// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

const String greeting = 'hi';
late int _count;

int get count {
  $init();
  return _count;
}

set count(int value) {
  $init();
  _count = value;
}

const int limit = 3;
late int _total;

int get total {
  $init();
  return _total;
}

set total(int value) {
  $init();
  _total = value;
}

late int _ticks;

int get ticks {
  $init();
  return _ticks;
}

set ticks(int value) {
  $init();
  _ticks = value;
}

late int _stored;

int get stored {
  $init();
  return _stored;
}

set stored(int value) {
  $init();
  _stored = value;
}

final List<String> prefixes = const <String>['p-'];
late final Palette _palette_warm;

final class Palette {
  final String name;

  const Palette(this.name);

  static Palette get warm {
    $init();
    return _palette_warm;
  }

  static Palette named(String n) => Palette('${temper.listGet(prefixes, 0)}$n');
}

final Palette favorite = Palette.warm;

int bump() {
  count = (count + 1).toSigned(32);
  total = (total + count).toSigned(32);
  return count;
}

void tick() {
  $init();
  ticks = (ticks + 1).toSigned(32);
}

void store(int n) {
  $init();
  stored = n;
}

late int _steps;

int get steps {
  $init();
  return _steps;
}

set steps(int value) {
  $init();
  _steps = value;
}

int stepTwice() {
  steps = (steps + 1).toSigned(32);
  final int stepped = step();
  return (stepped + steps).toSigned(32);
}

int step() {
  steps = (steps + 1).toSigned(32);
  return steps;
}

String report() {
  $init();
  return '$greeting ${bump()} of $limit $total';
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _count = 0;
  _total = 10;
  _ticks = 0;
  _stored = 0;
  var local = 1;
  _palette_warm = Palette.named('warm');
  _steps = 0;
  local = (local + limit).toSigned(32);
  print(report());
  print(report());
  print('local $local');
  print('${_palette_warm.name} ${favorite.name}');
  print('then ${stepTwice()}');
  store(5);
  print('stored $_stored');
}
