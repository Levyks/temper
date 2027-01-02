// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:core' as core;
import 'dart:core';

import 'package:modules/core.dart' as core2;
import 'package:modules/helpers.dart' as helpers;
import 'package:modules/modules.dart' as modules;
import 'package:modules/state.dart' as state;
import 'package:renamed/renamed.dart' as renamed;
import 'package:temper_core/temper_core.dart' as temper;

core.int both(core.int n) {
  $init();
  return ((modules.sum(n) + helpers.twice(n)).toSigned(32) + helpers.base).toSigned(32);
}

core.int viaRule(helpers.Rule rule) {
  $init();
  return helpers.applied(rule, 1);
}

final class Joined
    with modules.On<String Function(String item)>, modules.Applies {
  final String s;

  const Joined(this.s);

  String apply(String Function(String item) f) => '${f(s)}j';
}

final class Chained
    with modules.On<String Function(String item)>, modules.Applies, modules.Again {
  final String s;

  const Chained(this.s);

  String apply(String Function(String item) f) => '${f(s)}c';
}

final class Plain
    with modules.On<String Function(String item)>, modules.Plainly {
  final String s;

  const Plain(this.s);

  String apply(String Function(String item) f) => '${f(s)}p';
}

final class OnlySteps with modules.Steps {
  final String s;

  const OnlySteps(this.s);

  String apply(String Function(String item) f) => '${f(s)}o';
}

final class Barrel with helpers.Vessel, helpers.Tank {
  final String name;
  final core.int size;
  core.int level;

  Barrel(this.name, this.size, this.level);

  core.int drain() {
    level = (level - 1).toSigned(32);
    return level;
  }
}

final class Drum with helpers.Vessel, helpers.Tank {
  core.int _held;

  Drum() : _held = 0;

  String get name => 'd';

  core.int get size => 5;

  core.int get level => _held;

  set level(core.int newLevel) {
    _held = newLevel;
  }

  core.int drain() => 0;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  modules.$init();
  helpers.$init();
  core2.$init();
  renamed.$init();
  state.$init();
  core.print('both ${both(2)}');
  final third = core2.Ratio(1, 3);
  final value = 'ratio ${third.eq(core2.Ratio(3, 9))} ';
  final core2.Ratio? left = core2.ratioOf(2, 6);
  final string = '$value${left == null ? false : left.eq(third)} ';
  final core2.Ratio? left2 = core2.ratioOf(1, 0);
  core.print('$string${left2 == null ? false : left2.eq(third)}');
  final core.int ruledBy = viaRule((core.int x) => temper.int32Mul(x, 5));
  core.print('viaRule $ruledBy');
  final helpers.Rule added = helpers.ruleOf(2);
  final List<helpers.Rule> rules =
      temper.listOf(<helpers.Rule>[added, helpers.ruleOf(3)]);
  core.print(
    'ruleOf ${added(1)} ${helpers.applied(temper.listGet(rules, 1), 1)}',
  );
  final String Function(String item) doubled = (String x) => '${x}d';
  final joined = Joined('b');
  final String fived = joined.apply((String x) => '${x}5');
  core.print(
    'joined ${modules.viaApplies(joined)} ${modules.viaOn<String Function(String item)>(joined, doubled)} ${joined.apply(doubled)} $fived',
  );
  final chained = Chained('c');
  core.print(
    'chained ${modules.viaAgain(chained)} ${modules.viaApplies(chained)} ${modules.viaOn<String Function(String item)>(chained, doubled)} ${chained.apply(doubled)}',
  );
  final plain = Plain('p');
  core.print(
    'plainly ${modules.viaPlainly(plain)} ${modules.viaOn<String Function(String item)>(plain, doubled)} ${plain.apply(doubled)}',
  );
  final onlySteps = OnlySteps('o');
  core.print(
    'steps ${modules.viaSteps(onlySteps)} ${onlySteps.apply(doubled)}',
  );
  core.print(
    'filled ${helpers.filled(Barrel('b', 8, 0))} ${helpers.filled(Drum())}',
  );
  final checked = renamed.Checked(renamed.lambda(renamed.native));
  core.print('renamed ${checked.delete()} ${checked.local} ${checked.end}');
  final b = renamed.Builtins(4);
  core.print(
    'builtins ${b.hash} ${b.get(1)} ${b.set(3)} ${b.map(5)} ${b.format()} ${b.int} ${b.later()}',
  );
  core.print(b.print());
  state.Spot far;
  final spread = state.Spot(3, 4);
  far = state.Spot(9, spread.y);
  core.print('spot far ${far.x} ${far.y}');
}
