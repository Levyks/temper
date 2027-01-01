// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

abstract mixin class I {
  String get place => 'Byron Bay';
}

final class C with I {}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final c = C();
  print('Goodbye, gotta run, ${c.place}!');
}
