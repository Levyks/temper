// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class Bar {
  final Foo? x;

  const Bar(this.x);
}

final class Foo {
  final Bar? x;

  const Foo(this.x);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final emptyFoo = Foo(null);
  final emptyBar = Bar(null);
  final nonEmptyFoo = Foo(emptyBar);
  print('emptyFoo.x has Foo -> ${emptyFoo.x != null}');
  print('nonEmptyFoo.x has Foo -> ${nonEmptyFoo.x != null}');
}
