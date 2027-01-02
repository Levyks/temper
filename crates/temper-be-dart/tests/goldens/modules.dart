// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;

import 'core.dart' as core;
import 'garage.dart' as garage2;
import 'garage/marks.dart' as marks;
import 'helpers.dart' as helpers;
import 'helpers/deep.dart' as deep;
import 'machine.dart' as machine;
import 'parts/regex.dart' as regex;
import 'state.dart' as state2;

final class Engine {
  final String name;

  const Engine(this.name);
}

const int base2 = 1;

int sum(int n) {
  $init();
  return ((helpers.twice(n) + helpers.base).toSigned(32) + base2).toSigned(32);
}

int ruled(int n) {
  $init();
  int rule(int x) => (x + 3).toSigned(32);
  return helpers.applied(rule, n);
}

abstract mixin class Applies {
  String apply(String Function(String item) f);
}

abstract mixin class On<T> {
  String apply(T f);
}

abstract mixin class Again implements On<String Function(String item)> {
  @override
  String apply(String Function(String item) f);
}

abstract mixin class Plainly implements On<String Function(String item)> {}

abstract mixin class Steps {
  String apply(String Function(String item) f);
}

final class Paired implements Steps, On<String Function(String item)> {
  final String s;

  const Paired(this.s);

  @override
  String apply(String Function(String item) f) => f(s);
}

String viaApplies(Applies a) {
  $init();
  return a.apply((String x) => '${x}1');
}

String viaSteps(Steps a) {
  $init();
  return a.apply((String x) => '${x}2');
}

String viaOn<T>(On<T> a, T f) {
  $init();
  return a.apply(f);
}

String viaAgain(Again a) {
  $init();
  return a.apply((String x) => '${x}3');
}

String viaPlainly(Plainly a) {
  $init();
  return a.apply((String x) => '${x}4');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  helpers.$init();
  final Uint8List bytes = temper.bytesFromHex('010203');
  final int calls2 = helpers.calls;
  print(deep.greet('modules'));
  print('sum ${sum(3)}');
  print('share ${core.share(7, 2)} ${helpers.intDoubled(21)}');
  print('${Engine('own').name}, ${machine.describe()}');
  helpers.bump();
  helpers.bump();
  print('calls $calls2');
  print('calls now ${helpers.bump()}');
  print('ruled ${ruled(4)}');
  final half = core.Ratio(1, 2);
  final value1 = '${half.eq(core.Ratio(2, 4))} ';
  final core.Ratio? left = core.ratioOf(3, 6);
  final string = '$value1${left == null ? false : left.eq(half)} ';
  final core.Ratio left2 = half;
  final core.Ratio? right = core.ratioOf(1, 0);
  print('$string${!(right == null ? false : left2.eq(right))}');
  final String Function(String item) tripled = (String x) => '${x}t';
  final paired = Paired('a');
  final String added = paired.apply((String x) => '${x}5');
  print(
    'paired ${viaSteps(paired)} ${viaOn<String Function(String item)>(paired, tripled)} ${paired.apply(tripled)} $added',
  );
  state2.Spot moved;
  final spread = state2.Spot(1, 2);
  moved = state2.Spot(spread.x, 5);
  state2.Tag tag;
  final spread2 = state2.Tag('t');
  tag = state2.Tag(spread2.name, 3);
  state2.Both<String?> both;
  final spread3 = state2.Both<String?>(null, 'b');
  both = state2.Both<String?>(spread3.first, 'c');
  final String? subject = tag.name;
  final String? subject2 = both.first;
  final String? subject3 = both.second;
  final names = '${subject == null ? '-' : subject} ${subject2 == null ? '-' : subject2} ${subject3 == null ? '-' : subject3}';
  print('spot ${moved.x} ${moved.y} $names ${tag.with_(1)}');
  print(garage2.garage());
  print('${regex.Wheel().spokes()} ${marks.isMagic(bytes)}');
}
