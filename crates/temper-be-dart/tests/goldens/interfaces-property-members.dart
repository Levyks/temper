// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class I {
  String get x;
}

abstract mixin class J implements I {}

IT leastX<IT extends I>(IT a, IT b) {
  if (temper.compareStrings(a.x, b.x) < 0) {
    return a;
  } else {
    return b;
  }
}

final class C implements J {
  @override
  String x;

  C(this.x);
}

final class D<T extends I> {
  final T thing;

  const D(this.thing);
}

sealed class SI<T extends I> {
  T get thing;
}

final class SSub<T extends I> implements SI<T> {
  @override
  final T thing;

  const SSub(this.thing);
}

abstract mixin class Holder<T> {
  T get held;

  List<T> heldAnd(T other) => temper.listOf(<T>[held, other]);
}

abstract mixin class Labeled<L, T> implements Holder<T> {
  String label(L l);
}

final class LabeledSub with Holder<C> implements Labeled<String, C> {
  @override
  final C held;

  const LabeledSub(this.held);

  @override
  String label(String l) => '$l: ${held.x}';
}

abstract mixin class Named {
  String get name;

  String greet() => 'Hi, $name';
}

final class Person with Named {
  @override
  final String name;

  const Person(this.name);
}

sealed class High {
  @override
  String toString();

  bool eq(High other);
}

final class Low1 implements High {
  final int i;

  const Low1(this.i);

  @override
  String toString() => 'Low1($i)';

  @override
  bool eq(High other) {
    if (other is Low1) {
      return i == other.i;
    } else {
      return false;
    }
  }
}

sealed class Mid implements High {}

final class Low2 implements Mid {
  final String s;

  const Low2(this.s);

  @override
  String toString() => 'Low2($s)';

  @override
  bool eq(High other) {
    if (other is Low2) {
      return s == other.s;
    } else {
      return false;
    }
  }
}

final class Low3 implements Mid {
  @override
  String toString() => 'Low3';

  @override
  bool eq(High other) => other is Low3;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final a = C('foo');
  final b = C('bar');
  print('leastX of ${a.x} and ${b.x} is ${leastX(a, b).x}.');
  final I i = a;
  print('As an I, a.x is ${i.x}.');
  final di = D<I>(a);
  final dj = D<J>(a);
  print('Generically, x is ${di.thing.x}.');
  print('Genericallier, x is still ${dj.thing.x}.');
  final SI<C> si = SSub<C>(a);
  print('Sealed thing is ${si.thing.x}.');
  final Labeled<String, C> labeled = LabeledSub(a);
  final List<C> heldAnd = labeled.heldAnd(b);
  print('Labeled thing is ${labeled.label('first')}.');
  print('Held are ${labeled.held.x} and ${temper.listGet(heldAnd, 1).x}.');
  final person = Person('Ada');
  final Named named = person;
  print('${person.name}, ${named.name}, ${named.greet()}.');
  final High high1 = Low1(11);
  final High high1b = Low1(12);
  final High high1c = Low1(12);
  final High high2 = Low2('two');
  final High high2b = Low2('to be');
  final High high2c = Low2('to be');
  final High high3 = Low3();
  final High high3b = Low3();
  final List<MapEntry<High, High>> pairs = temper.listOf(
    <MapEntry<High, High>>[
      MapEntry<High, High>(high1, high1b),
      MapEntry<High, High>(high1b, high1c),
      MapEntry<High, High>(high1, high2),
      MapEntry<High, High>(high2, high2b),
      MapEntry<High, High>(high2b, high2c),
      MapEntry<High, High>(high1, high3),
      MapEntry<High, High>(high3, high3b),
    ],
  );
  final int length = pairs.length;
  var i2 = 0;
  while (i2 < length) {
    final MapEntry<High, High> pair = temper.listGet(pairs, i2);
    i2 = (i2 + 1).toSigned(32);
    print(
      '${pair.key.toString()} == ${pair.value.toString()}: ${pair.key.eq(pair.value)}',
    );
  }
}
