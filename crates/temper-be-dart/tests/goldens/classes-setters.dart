// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class Foo {
  String _backing;

  Foo(String backing) : _backing = backing;

  String get bar => _backing;

  set bar(String value) {
    _backing = value;
  }
}

final class Bar {
  String _backing;

  Bar(String backing) : _backing = backing;

  String get bar => _backing;

  set _bar(String value) {
    _backing = value;
  }

  void usingSet(String value) {
    _bar = value;
  }
}

abstract mixin class Whatever {
  int get something;

  set something(int blah);
}

final class ConcreteWhatever implements Whatever {
  @override
  int something;

  ConcreteWhatever(this.something);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(Foo('initial').bar);
  final foo = Foo('initial');
  foo.bar = 'next';
  print(foo.bar);
  final bar = Bar('initial');
  bar.usingSet('next');
  print(bar.bar);
  final Whatever what = ConcreteWhatever(4);
  what.something = 5;
  print('something set to ${what.something}');
}
