// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

abstract mixin class Slappy {
  int get thingums;
}

final class Slippy implements Slappy {
  bool checkOverridden() => thingums == 1;

  bool checkOwn() => thingumses == 2;

  @override
  int get thingums => 3;

  int get thingumses => 4;
}

abstract mixin class A {
  String a() => 'A wins!';

  String get thing => 'A has thing!';
}

abstract mixin class B implements A {}

abstract mixin class C implements A {
  @override
  String a() => 'C wins!';

  @override
  String get thing => 'C has thing!';
}

final class D with A, C implements B {}

abstract mixin class ASplit {
  String a() => 'A wins!';
}

abstract mixin class BSplit implements ASplit {}

abstract mixin class CSplit {
  String a() => 'C wins!';
}

final class DSplit with ASplit, CSplit implements BSplit {}

abstract mixin class ADeep {
  String a() => 'A wins!';
}

abstract mixin class B1Deep implements ADeep {
  @override
  String a() => 'B1 wins!';
}

abstract mixin class B2Deep implements B1Deep {}

abstract mixin class CDeep implements ADeep {}

final class DDeep with ADeep, B1Deep implements B2Deep, CDeep {}

final class EDeep with B1Deep, ADeep implements CDeep, B2Deep {}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final slippy = Slippy();
  final Slappy slappy = slippy;
  print('${slippy.thingums}');
  print('${slappy.thingums}');
  print('${slippy.thingumses}');
  print('${slippy.checkOverridden()}');
  print('${slippy.checkOwn()}');
  print(D().a());
  print(D().thing);
  print(DSplit().a());
  print(DDeep().a());
  print(EDeep().a());
}
